#!/usr/bin/env bash
# NPZ TACTICAL MAP — data collector runner (VPS cron)
# Usage: ./run-agent.sh <prompt-file> <label>
# Runs Claude Code headless to refresh data/*.json, validates ALL json,
# then commits & pushes. Сайт читает data/*.json напрямую из GitHub raw —
# обновление видно БЕЗ редеплоя Vercel (на след. 5-мин опросе).
set -uo pipefail

# --- Распознавание обрыва сети (чистая функция, проверяется `--selftest`) ---
# Ровно та подпись, которую печатает сам claude CLI, когда не может открыть сокет
# к API. Узко намеренно: «Could not resolve host» из результата WebFetch — это
# нерабочий ИСТОЧНИК, а не обрыв у нас, и повтором он не чинится.
_is_net_failure() {
  grep -qE 'API Error: Unable to connect to API|API Error: Connection error'
}

if [ "${1:-}" = "--selftest" ]; then
  printf 'API Error: Unable to connect to API (ConnectionRefused)\n'  | _is_net_failure || { echo "FAIL: ConnectionRefused не распознан";  exit 1; }
  printf 'API Error: Unable to connect to API (FailedToOpenSocket)\n' | _is_net_failure || { echo "FAIL: FailedToOpenSocket не распознан"; exit 1; }
  printf 'WebFetch: Could not resolve host: example.com\n'            | _is_net_failure && { echo "FAIL: дохлый источник принят за обрыв сети"; exit 1; }
  printf 'Готов запустить обновление? Жду одобрения.\n'               | _is_net_failure && { echo "FAIL: пустой прогон принят за обрыв сети";  exit 1; }
  echo "run-agent.sh --selftest OK: обрыв сети отличим от дохлого источника и пустого прогона"
  exit 0
fi

# load local secrets (ANTHROPIC_API_KEY и пр.) — файл ВНЕ репозитория
# ponytail: NPZ_ENGINE, заданный ВЫЗЫВАЮЩИМ (crontab/shell), не должен затираться
# значением из .npz-agent.env — .env трогать не велено (там же и секреты), а
# .env исторически прибит на NPZ_ENGINE=claude (ручной откат 22.07, так и не снятый —
# 1578 прогонов claude vs 0 openrouter). Приоритет вызывающего восстанавливает ротацию
# без правки .env.
_NPZ_ENGINE_CALLER="${NPZ_ENGINE:-}"
[ -f /root/.npz-agent.env ] && . /root/.npz-agent.env
[ -f "$HOME/.npz-agent.env" ] && . "$HOME/.npz-agent.env"
[ -n "$_NPZ_ENGINE_CALLER" ] && NPZ_ENGINE="$_NPZ_ENGINE_CALLER"
# 08.10.2026, решение владельца: агенты — сразу на Haiku. Free-пул OpenRouter отказал в 37 из 40
# прогонов, каждый отказ держал общий лок до 15 мин, и сборщик ударов 06–08.10 семь раз подряд
# не дождался лока (мимо прошёл Омский НПЗ). Ротацию вернуть — только явно NPZ_ENGINE_FORCE_ROTATE=1.
[ "${NPZ_ENGINE_FORCE_ROTATE:-0}" = 1 ] || NPZ_ENGINE=claude

REPO="${NPZ_REPO:-/root/npz-tactical-map}"
MODEL="${NPZ_MODEL:-claude-haiku-5-5}"
PROMPT_FILE="${1:?prompt file required}"
LABEL="${2:?label required}"

cd "$REPO" || { echo "repo not found: $REPO"; exit 1; }
mkdir -p agents/logs

# --- Serialize all LLM agent runs onto the single vCPU (sequential, no overlap).
# flock waits up to NPZ_LOCK_WAIT sec for the previous agent to finish; on timeout
# it logs a labelled SKIP and exits 0 so cron stays quiet. Per-label logs + this
# SKIP line show exactly which agent stalled. Non-LLM crons do not use this script.
# ponytail: one global lock; fine while everything shares a single vCPU.
exec 9>/var/lock/npz-agent.lock
if ! flock -w "${NPZ_LOCK_WAIT:-1900}" 9; then
  echo "=== [$LABEL] SKIP: another agent held the lock >${NPZ_LOCK_WAIT:-1900}s $(date -u +%FT%TZ) ==="
  exit 0
fi

echo "=== [$LABEL] model=$MODEL $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
git pull --rebase --quiet 2>/dev/null || git pull --quiet 2>/dev/null || true

PROMPT="$(cat "$PROMPT_FILE")"

# Снимок data/ ДО прогона. Сравнение до/после отличает «агент поработал» от
# «агент вышел с RC=0, не сделав ничего». Чужие правки, лежавшие тут заранее,
# в дельту не попадут.
# ponytail: снимок до/после, а не маппинг label→файл; чужой коммит ВО ВРЕМЯ прогона
# всё ещё может замаскировать пустой прогон — тогда нужен per-label целевой файл.
DATA_BEFORE="$(git status --porcelain data/ 2>/dev/null)"
RUN_START_TS="$(date +%s)"

# Файл, который агент ОБЯЗАН записать, даже если ничего не нашёл (пустым массивом).
# Для сборщиков ударов это inbox: архив им трогать нельзя (Read его не вмещает,
# Write перезаписывает целиком → усыхание), см. agents/merge-strikes-inbox.py.
AGENT_OUT=""
case "$LABEL" in
  strikes|strikes-*|newswatch) AGENT_OUT="data/strikes-inbox.json" ;;
  world-events) AGENT_OUT="data/world/events-queue.json" ;;
esac

# 🔴 22.10.2026: инцидент «strikes stale_dead 18ч». merge-strikes-inbox.py после каждого
# прогона оставляет в inbox `[]`. Haiku 5.5 видит «файл уже []», решает «менять нечего»,
# НЕ пишет файл — mtime старый — раннер считает прогон пустым (RC=0, heartbeat НЕ пишем),
# хотя агент честно отработал (16:35 и ретрай: см. strikes.log). Итог: heartbeat встал на
# 04:36, данные не штамповались — healthcheck: stale_dead. Лечение: перед прогоном убираем
# ПУСТОЙ inbox (`[]`), чтобы агент вынужден был его создать; непустой (недовлитый) не трогаем.
# Отката не нужно: любой сбой ниже делает `git checkout HEAD -- data/`, merge при успехе
# сам пишет `[]` обратно.
if [ -n "$AGENT_OUT" ] && [ -f "$AGENT_OUT" ] && [ "$(tr -d '[:space:]' < "$AGENT_OUT")" = "[]" ]; then
  rm -f "$AGENT_OUT"
fi

# Hard cap the agent run so a hung CLI can't block the cron slot forever.
# `timeout` exits 124 on timeout (treated as failure below). Skip the wrapper
# if `timeout` is unavailable (e.g. stock macOS without coreutils).
TIMEOUT_WRAP="timeout ${NPZ_AGENT_TIMEOUT:-1800}"
command -v timeout >/dev/null 2>&1 || TIMEOUT_WRAP=""

# --- Ротация движков (2026-09-23, чинили по поручению Серёги): OpenRouter-free
# (через mimo CLI, см. /usr/local/bin/mimo-rotate) — ОСНОВНЫЕ исполнители → Claude
# Haiku — ТОЛЬКО подстраховка. NPZ_ENGINE=claude — принудительно только Claude.
# mimotoken/mimo-v2.5-pro (MiMo-подписка) исключена из цепочки 23.09: `Invalid API
# Key` при живом тесте — платная ступень мертва, тратить на неё слот бессмысленно.
# Не-Claude движкам добавляется преамбула с заменой WebSearch/WebFetch
# (agents/websearch.sh = Tavily, curl) — сами спеки не трогаем.
#
# Явный список моделей (не дефолт mimo-rotate — тот всё ещё ставит первой мёртвую
# mimotoken и живую-но-перегруженную ultra-550b): 4 free-модели с tool calling и
# большим контекстом, проверены живым chat-запросом 23.09 —
#   nex-n2.5-pro и nemotron-3.5-lightning ответили сразу; nemotron-3-super и
#   laguna-s-2.1 (прежние) в моменте отдали 429/503 (перегруз), но это норма для
#   free-пула — держим их дальше по цепочке как рабочий запасной путь.
# MIMO_MODELS, если задан вызывающим, не перезаписываем (тот же принцип, что и с
# NPZ_ENGINE выше).
# world-events (14.10.2026): общий пул содержит nex-n2.5-pro, которого уже нет в каталоге OpenRouter
# (и qwen3.8-27b:free даёт ProviderModelNotFound) — для разведчика мира свой пул из моделей, реально
# присутствующих в /api/v1/models с tools. Общий пул других агентов не трогаем. Явный MIMO_MODELS важнее.
if [ "${LABEL:-}" = "world-events" ] && [ -z "${MIMO_MODELS:-}" ]; then
  MIMO_MODELS="openrouter/nvidia/nemotron-3.5-lightning:free openrouter/nvidia/nemotron-3-super-120b-a12b:free openrouter/poolside/laguna-s-2.1:free openrouter/poolside/laguna-xs-2.1:free openrouter/google/gemma-4-31b-it:free"
fi
export MIMO_MODELS="${MIMO_MODELS:-openrouter/nex-agi/nex-n2.5-pro:free openrouter/nvidia/nemotron-3.5-lightning:free openrouter/nvidia/nemotron-3-super-120b-a12b:free openrouter/poolside/laguna-s-2.1:free}"

RC=1
# claude CLI 2.1.173 не имеет --max-turns (проверено --help) — раздувание сессий
# (были ночные прогоны на 106 turns) ограничиваем ближайшим рабочим эквивалентом,
# --max-budget-usd (подтверждено живым прогоном 23.09: флаг принимается и на
# OAuth-подписке, не только на API-ключе). $2 — щедрый потолок для Haiku на один
# JSON-апдейт; обычный прогон стоит центы.
CLAUDE_MAX_BUDGET_USD="${NPZ_CLAUDE_MAX_BUDGET_USD:-2.00}"
# Преамбула ОБЯЗАТЕЛЬНА для не-Claude движков (замена инструментов) — без неё
# mimo-путь пропускаем, уходим сразу в claude (молча потерять её нельзя, Codex-ревью 22.07).
if [ "${NPZ_ENGINE:-rotate}" = "rotate" ] && command -v mimo-rotate >/dev/null 2>&1 \
   && [ -s agents/engine-preamble-generic.md ]; then
  GENERIC_PROMPT="$(cat agents/engine-preamble-generic.md)
$PROMPT"
  # env -u: не отдавать секреты из .npz-agent.env внешне-модельному агенту (env-утечка;
  # websearch.sh сам пересорсит ключ в рантайме). Файл на диске root-агенту всё равно
  # доступен — остаточный риск принят (ключ Tavily одноразовый/заменяемый).
  env -u TAVILY_API_KEY MIMO_TIMEOUT="${NPZ_MIMO_TIMEOUT:-900}" MIMO_MODELS="$MIMO_MODELS" mimo-rotate "$GENERIC_PROMPT" \
    > "agents/logs/${LABEL}.log" 2>&1
  RC=$?
  # Какая именно модель отработала/фолбэкнула — по своим же маркерам mimo-rotate
  # (`mimo-rotate → <model>` / `... failed; trying next`), которые иначе видны только
  # в per-label логе, не в cron.log.
  _WON="$(grep '^mimo-rotate →' "agents/logs/${LABEL}.log" 2>/dev/null | grep -v 'failed' | tail -1 | sed 's/^mimo-rotate → //')"
  if [ "$RC" = "0" ]; then
    echo "engine mimo-rotate exit: $RC (модель: ${_WON:-?})"
  else
    echo "engine mimo-rotate exit: $RC (все openrouter free-модели отказали — фолбэк в claude)"
    # упавший движок мог оставить полузаписанные файлы — чистим (дерево И индекс) перед fallback
    git checkout HEAD -- data/ 2>/dev/null || true
  fi
fi
if [ "$RC" != "0" ]; then
  $TIMEOUT_WRAP claude-run -p "$PROMPT" \
    --model "$MODEL" \
    --effort high \
    --max-budget-usd "$CLAUDE_MAX_BUDGET_USD" \
    --allowedTools "Read,Edit,Write,WebSearch,WebFetch" \
    --permission-mode acceptEdits \
    >> "agents/logs/${LABEL}.log" 2>&1
  RC=$?
  echo "engine claude($MODEL) exit: $RC"
  # Лимит подписки (claude CLI: «hit your … limit») — повтор тем же Haiku по API-ключу владельца
  # (/root/.anthropic-api-key, 600, вне репо; выдан 08.10.2026). Только при лимите: ключ платный.
  if [ "$RC" != "0" ] && [ -s /root/.anthropic-api-key ] \
     && tail -5 "agents/logs/${LABEL}.log" | grep -qi "hit your .*limit\|usage limit\|rate.limit"; then
    git checkout HEAD -- data/ 2>/dev/null || true
    ANTHROPIC_API_KEY="$(cat /root/.anthropic-api-key)" $TIMEOUT_WRAP claude -p "$PROMPT" \
      --model "$MODEL" \
      --effort high \
      --max-budget-usd "$CLAUDE_MAX_BUDGET_USD" \
      --allowedTools "Read,Edit,Write,WebSearch,WebFetch" \
      --permission-mode acceptEdits \
      >> "agents/logs/${LABEL}.log" 2>&1
    RC=$?
    echo "engine claude($MODEL) api-key exit: $RC"
  fi
fi

# --- Обрыв сети: дождаться возврата и повторить один раз (21.08.2026) ---
# 21.08 пять агентов подряд легли на `API Error: Unable to connect to API
# (ConnectionRefused / FailedToOpenSocket)` — на VPS отвалилась сеть. Работу они
# успели сделать (готовый ответ остался в agents/logs/<label>.log), потерялся
# только коммит; heartbeat не записан → «5 агентов не на связи» до следующего
# слота через 12 ч.
# Ждём именно ВОЗВРАТА сети, а не «просто ещё раз»: слепой повтор при мёртвом DNS
# сожжёт второй 30-минутный слот впустую, а под глобальным flock ещё и придержит
# очередь. Проба дешёвая и возвращается мгновенно, когда сеть уже жива, — поэтому
# второму агенту в пачке ждать уже не придётся.
# ponytail: один повтор после ожидания, не цикл — устойчивый обрыв остаётся
# честным падением, его ловит watchdog. Потолок ожидания — NPZ_NET_WAIT (600с),
# заведомо меньше NPZ_LOCK_WAIT (1900с), чтобы очередь не голодала.
_net_up() { curl -sS -o /dev/null -m 8 https://api.anthropic.com/v1/messages >/dev/null 2>&1; }

if [ "$RC" != "0" ] && tail -c 2000 "agents/logs/${LABEL}.log" 2>/dev/null | _is_net_failure; then
  _net_budget="${NPZ_NET_WAIT:-600}"
  _net_start=$(date +%s)
  _net_deadline=$(( _net_start + _net_budget ))
  echo "!! [$LABEL] обрыв сети (RC=$RC) — жду возврата, потолок ${_net_budget}с"
  while ! _net_up; do
    [ "$(date +%s)" -ge "$_net_deadline" ] && break
    sleep 20
  done
  if _net_up; then
    echo "[$LABEL] сеть вернулась через $(( $(date +%s) - _net_start ))с — повтор той же задачи"
    # Откат ДО повтора: упавший прогон мог оставить полузаписанный файл, иначе
    # модель перечитает собственный обрывок (та же причина, что у json-повтора ниже).
    git checkout HEAD -- data/ 2>/dev/null || true
    $TIMEOUT_WRAP claude-run -p "$PROMPT" \
      --model "$MODEL" \
      --effort high \
      --max-budget-usd "$CLAUDE_MAX_BUDGET_USD" \
      --allowedTools "Read,Edit,Write,WebSearch,WebFetch" \
      --permission-mode acceptEdits \
      >> "agents/logs/${LABEL}.log" 2>&1
    RC=$?
    echo "engine claude($MODEL) net-retry exit: $RC"
  else
    echo "!! [$LABEL] сеть не вернулась за ${_net_budget}с — честное падение, разбирать по heartbeat"
  fi
fi

# A failed agent (incl. timeout=124) may have left half-written data. Revert any
# partial changes and DO NOT commit — better no update than a corrupt/partial one.
# The skipped heartbeat is the watchdog's signal that this run failed.
if [ "$RC" != "0" ]; then
  # 16.12.2026: движок может вернуть rc=1 уже ПОСЛЕ того, как агент записал
  # валидный strikes-inbox (checkpoint/subagent). Не терять найденные удары:
  # если inbox непустой и JSON валиден — идём в merge, а не откатываем.
  if [[ "$LABEL" == strikes* ]] && [ -f "$AGENT_OUT" ] && python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if isinstance(d,list) and len(d)>0 else 1)" "$AGENT_OUT" 2>/dev/null; then
    echo "!! agent RC=$RC, но $AGENT_OUT содержит валидные удары — не откатываю, иду в merge"
    RC=0
  else
    echo "!! agent failed (RC=$RC) — reverting data/, no commit"
    git checkout HEAD -- data/ 2>/dev/null || true
    exit "$RC"
  fi
fi

# Validate ALL data json — revert everything on any corruption.
# Runs BEFORE the heartbeat write so a corrupt run does not get its heartbeat
# reverted along with the bad data (the heartbeat must survive to prove liveness).
# Factored into a function: the strikes/newswatch retry below (01.08) needs to
# re-validate after a second attempt too.
validate_data_json() {
  local bad=0
  for f in data/*.json; do
    python3 -c "import json, sys; json.load(open(sys.argv[1]))" "$f" 2>/dev/null || { echo "!! INVALID: $f"; bad=1; }
  done
  return "$bad"
}
# 🔴 02.08: fuel-market дважды подряд отдал битый JSON (модель пишет файл сырым текстом
# и оставляет висячую запятую). Guard честно откатывал и выходил — но БЕЗ heartbeat, и
# агент числился мёртвым 21+ ч при расписании раз в 12 ч: один плохой прогон стоил всего
# слота. Ретрай на пустой прогон ниже сюда не доставал — он ловит «файл не записан», а не
# «записан мусор». Даём тот же один быстрый повтор, что и там.
# Откат ДО повтора обязателен: иначе модель перечитает собственный сломанный файл.
# ponytail: один повтор, не цикл — стабильный отказ модели остаётся честным падением.
if ! validate_data_json; then
  echo "!! [$LABEL] битый JSON (попытка 1) — откатываю data/ и повторяю ту же задачу"
  git checkout HEAD -- data/
  $TIMEOUT_WRAP claude-run -p "$PROMPT" \
    --model "$MODEL" \
    --effort high \
    --max-budget-usd "$CLAUDE_MAX_BUDGET_USD" \
    --allowedTools "Read,Edit,Write,WebSearch,WebFetch" \
    --permission-mode acceptEdits \
    >> "agents/logs/${LABEL}.log" 2>&1
  RC=$?
  echo "engine claude($MODEL) json-retry exit: $RC"
  if [ "$RC" != "0" ] || ! validate_data_json; then
    echo "reverting data/ due to invalid JSON (после повтора)"
    git checkout HEAD -- data/
    exit 1
  fi
  echo "[$LABEL] повтор дал валидный JSON — продолжаем"
fi

# We only reach here on a successful, JSON-valid run (RC=0 — failures exited above).
# Stamp this label's heartbeat so the watchdog can tell "alive, no news"
# (stale_alive) from "dead" (stale_dead). git-sync.sh writes the heartbeat into the
# same commit (and re-applies it if a rebase auto-resolve takes upstream's
# heartbeats.json), so liveness can never be silently dropped.
# Commit/push via the safe helper: atomic data/last-sync.txt stamp, conflict-marker
# guard, clean-tree rebase retry (never --autostash). See agents/git-sync.sh.
# Если git-sync отказал (pre-commit guard забраковал результат — например, агент
# обрезал архив strikes.json), рабочее дерево ОСТАЁТСЯ грязным. Соседняя рутина
# через минуту делает `git add data/` и заметает чужой забракованный файл в свой
# коммит — так 11.07 (172→67) и 12.07 (75→2) архив ударов утёк в прод под чужими
# сообщениями «update AZS statuses» / «health: watchdog», хотя guard честно
# блокировал коммит самого агента. Откатываем: забракованные данные не должны
# пережить свой запуск.
# Сборщик ударов: признак работы — записанный inbox, а НЕ diff по data/.
# «Новых ударов нет» → агент пишет [] поверх [] → содержимое не изменилось, но прогон
# честный. А вот нетронутый файл = агент не работал (15.07: просил разрешение, RC=0).
#
# 01.08: поймано вживую — headless `claude -p` изредка (модель, не окружение)
# отвечает текстом-подтверждением задачи вместо записи файла (см. agents/logs/
# strikes.log хвост за 2026-08-01). Раньше это стоило всего 12-часового
# cron-слота сборки ударов до следующего запуска — healthcheck успевал
# закричать «сбор сломан». Один быстрый повтор того же промпта в этом же
# запуске закрывает разрыв дешевле простоя.
# ponytail: один retry, не цикл — стабильный отказ модели пусть остаётся
# честным пустым прогоном (heartbeat не пишем, как и раньше).
if [ -n "$AGENT_OUT" ]; then
  _out_ts="$( [ -f "$AGENT_OUT" ] && stat -c %Y "$AGENT_OUT" 2>/dev/null || echo 0 )"
  if [ "$_out_ts" -lt "$RUN_START_TS" ]; then
    echo "!! [$LABEL] пустой прогон (попытка 1) — $AGENT_OUT не записан, повтор той же задачи"
    $TIMEOUT_WRAP claude-run -p "$PROMPT" \
      --model "$MODEL" \
      --effort high \
      --max-budget-usd "$CLAUDE_MAX_BUDGET_USD" \
      --allowedTools "Read,Edit,Write,WebSearch,WebFetch" \
      --permission-mode acceptEdits \
      >> "agents/logs/${LABEL}.log" 2>&1
    RC=$?
    echo "engine claude($MODEL) retry exit: $RC"
    if [ "$RC" != "0" ]; then
      echo "!! agent retry failed (RC=$RC) — reverting data/, no commit"
      git checkout HEAD -- data/ 2>/dev/null || true
      exit "$RC"
    fi
    if ! validate_data_json; then
      echo "reverting data/ due to invalid JSON (retry)"
      git checkout HEAD -- data/
      exit 1
    fi
    _out_ts="$( [ -f "$AGENT_OUT" ] && stat -c %Y "$AGENT_OUT" 2>/dev/null || echo 0 )"
  fi
  if [ "$_out_ts" -lt "$RUN_START_TS" ]; then
    echo "!! [$LABEL] ПУСТОЙ ПРОГОН: RC=0, но агент не записал $AGENT_OUT (после повтора) — heartbeat НЕ пишем."
    echo "   Ответ агента (для разбора, хвост лога): $(tail -c 300 "agents/logs/${LABEL}.log" 2>/dev/null | tr "\n" " ")"
    exit 0
  fi
  # Влить найденное в полный архив: дедуп + пересчёт summary, без LLM.
  # Мерджер же обновляет data/strikes-recent.json — хвост, который читает агент.
  if ! python3 agents/merge-strikes-inbox.py; then
    echo "!! [$LABEL] merge-strikes-inbox отказал — откатываю data/, не коммитим"
    git checkout HEAD -- data/ 2>/dev/null || true
    exit 1
  fi
fi

DATA_AFTER="$(git status --porcelain data/ 2>/dev/null)"
if [ "$DATA_BEFORE" = "$DATA_AFTER" ]; then
  if [ -n "$AGENT_OUT" ]; then
    echo "=== [$LABEL] отработал, новых ударов нет — коммитить нечего, heartbeat пишем."
    bash agents/git-sync.sh "data(${LABEL}): heartbeat $(date -u +%Y-%m-%dT%H:%MZ)" "$LABEL" || true
    exit 0
  fi
  # Не-strike агент отработал вхолостую (RC=0, data/ не изменился). РАНЬШЕ heartbeat НЕ
  # писали → через 15ч ложное «мёртв», хотя агент ЖИВОЙ (просто нет новостей для
  # обновления — напр. npz-status: «новых ударов нет»). Теперь пишем.
  # Почему безопасно (не возвращает маскировку 15.07): тот баг был про агента, который
  # НЕ ЗАПУСКАЛСЯ (крон стоял, сосед fuel-market освежал generated_at) — это ловится
  # по-прежнему: не запустился = не отметился. Сюда попадаем ТОЛЬКО после чистого RC=0
  # + валидного JSON; хэнг = timeout RC=124 (обработан выше), а в headless `claude -p`
  # застрять на разрешении нельзя. Гард от мгновенного тихого краха: прогон длился ≥5с
  # (реальная работа с Read/WebFetch), иначе — подозрительно, heartbeat придерживаем.
  _dur=$(( $(date +%s) - RUN_START_TS ))
  if [ "$_dur" -ge 5 ]; then
    echo "=== [$LABEL] отработал вхолостую (RC=0, новых данных нет, ${_dur}с) — heartbeat пишем (жив)."
    bash agents/git-sync.sh "data(${LABEL}): heartbeat $(date -u +%Y-%m-%dT%H:%MZ)" "$LABEL" || true
  else
    echo "!! [$LABEL] МГНОВЕННЫЙ ПУСТОЙ ПРОГОН (${_dur}с): подозрение на тихий крах — heartbeat НЕ пишем."
    echo "   Ответ агента (для разбора, хвост лога): $(tail -c 300 "agents/logs/${LABEL}.log" 2>/dev/null | tr "\n" " ")"
  fi
  exit 0
fi

if ! bash agents/git-sync.sh "data(${LABEL}): sync $(date -u +%Y-%m-%dT%H:%MZ)" "$LABEL"; then
  echo "!! git-sync отказал (guard?) — откатываю только затронутые файлы"
  # 🔴 ЗДЕСЬ текла дыра усыхания архива. git-sync уже сделал `git add data/`, guard
  # заблокировал commit — файл остался В ИНДЕКСЕ. Прежний `git checkout -- data/`
  # восстанавливал ИЗ ИНДЕКСА, т.е. возвращал забракованный файл обратно в дерево.
  # Дерево оставалось грязным → сосед заметал брак своим `git add data/` под своим
  # сообщением («refresh radar state», «health: watchdog»). Так архив утекал в прод
  # 4 раза, хотя guard честно блокировал коммит самого агента. HEAD чинит и дерево,
  # и индекс — это свойство сохраняем для всего, что ниже откатываем.
  # 🔴 30.07: тот же откат, применённый ко ВСЕЙ data/, снёс 4 соседних сборщика,
  # чья работа к конфликту не имела отношения (простояли 16-35ч, 3 удара потерялись).
  # Откатываем узко:
  #   (а) пути, которых НЕ было "грязными" в DATA_BEFORE (снимок ДО этого прогона) —
  #       то, что грязным сделал ИМЕННО этот прогон (свой файл + last-sync.txt/
  #       heartbeats.json — их тоже штампует git-sync.sh на каждом прогоне);
  #   (б) плюс файлы с литеральными conflict-маркерами (тот же MARKER_RE, что и
  #       guard в git-sync.sh) — маркер никогда не бывает чьей-то легитимной
  #       работой, чей бы файл это ни был, поэтому его чистим безусловно; иначе
  #       чужой уже-грязный "брак", занесённый ДО этого прогона, блокировал бы
  #       guard всем соседям навсегда, а узкий откат его бы никогда не тронул.
  TOUCHED="$(comm -23 \
    <(git status --porcelain data/ 2>/dev/null | awk 'NF{print $2}' | sort -u) \
    <(printf '%s\n' "$DATA_BEFORE" | awk 'NF{print $2}' | sort -u))"
  MARKER_FILES="$(grep -lrE '^(<<<<<<<|=======|>>>>>>>)' data/ 2>/dev/null || true)"
  { printf '%s\n' "$TOUCHED"; printf '%s\n' "$MARKER_FILES"; } | sort -u | while IFS= read -r f; do
    [ -n "$f" ] && git checkout HEAD -- "$f"
  done
  exit 1
fi
