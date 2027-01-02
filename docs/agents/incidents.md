# Incidents — инбокс автоинцидентов для Hermes

Сюда автоматические сторожа (сейчас `agents/summary-watchdog.py`) пишут **OPEN**-инциденты,
которые Hermes должен разобрать. Это не журнал (журнал — `AGENT_ACTIVITY.md`), а короткий
список «что сломалось и что с этим сделать».

## Протокол для Hermes (обязательно)

1. На **каждом** запуске, сразу после `git pull --rebase` и чтения `AGENT_ACTIVITY.md`,
   прочитай этот файл. Любой блок со `status: OPEN` — задача с приоритетом сразу за
   указаниями оператора.
2. Выполни шаги из тела инцидента (они конкретные и самодостаточные).
3. Когда починил — поменяй в блоке `status: OPEN` → `status: RESOLVED` и допиши
   `resolved: <дата МСК> — <что сделал>`. Закоммить через `git-sync.sh` как обычную работу
   и оставь строку в `AGENT_ACTIVITY.md`.
4. Сторож сам закроет свой инцидент (`RESOLVED (авто)`), если проблема исчезнет к его
   следующему прогону (8:15/20:15 МСК). Но НЕ жди его — чини OPEN сам.
5. RESOLVED-блоки старше ~7 дней можно удалять при уборке.

Формат блока (STATUS = OPEN либо RESOLVED — это лишь пример, не живой инцидент):

```
## [STATUS] <id>
status: STATUS
opened: <дата МСК> — <кто/что завёл>
<диагноз>
Что сделать:
- <шаг 1>
- <шаг 2>
```

<!-- INCIDENTS BELOW (newest first) -->

## [OPEN] video-disk-2027-01-02
status: OPEN
opened: 2027-01-02 22:10 МСК — video-watchdog
сервер за 2027-01-02: disk-low. свободно 2.4 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] cover-fallback-2027-01-02
status: OPEN
opened: 2027-01-02 08:15 МСК — summary-watchdog
Карточка за 2027-01-02 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2027-01-02` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] video-disk-2027-01-02
status: RESOLVED
opened: 2027-01-02 03:00 МСК — video-watchdog
сервер за 2027-01-02: disk-low. свободно 1.9 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2027-01-02 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2027-01-01
status: OPEN
opened: 2027-01-01 20:20 МСК — video-watchdog
сервер за 2027-01-01: disk-low. свободно 2.5 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2027-01-01
status: RESOLVED
opened: 2027-01-01 15:30 МСК — video-watchdog
сервер за 2027-01-01: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2027-01-01 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2027-01-01
status: OPEN
opened: 2027-01-01 08:15 МСК — summary-watchdog
Карточка за 2027-01-01 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2027-01-01` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] video-disk-2027-01-01
status: RESOLVED
opened: 2027-01-01 03:00 МСК — video-watchdog
сервер за 2027-01-01: disk-low. свободно 1.3 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2027-01-01 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-12-31
status: OPEN
opened: 2026-12-31 20:20 МСК — video-watchdog
сервер за 2026-12-31: disk-low. свободно 2.4 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-31
status: RESOLVED
opened: 2026-12-31 14:50 МСК — video-watchdog
сервер за 2026-12-31: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-31 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-12-31
status: OPEN
opened: 2026-12-31 08:15 МСК — summary-watchdog
Карточка за 2026-12-31 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-12-31` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] video-disk-2026-12-31
status: RESOLVED
opened: 2026-12-31 03:00 МСК — video-watchdog
сервер за 2026-12-31: disk-low. свободно 1.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-31 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-12-30
status: OPEN
opened: 2026-12-30 20:20 МСК — video-watchdog
сервер за 2026-12-30: disk-low. свободно 2.5 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-30
status: RESOLVED
opened: 2026-12-30 16:30 МСК — video-watchdog
сервер за 2026-12-30: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-30 20:16 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-12-30
status: OPEN
opened: 2026-12-30 08:15 МСК — summary-watchdog
Карточка за 2026-12-30 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-12-30` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] video-disk-2026-12-30
status: RESOLVED
opened: 2026-12-30 03:00 МСК — video-watchdog
сервер за 2026-12-30: disk-low. свободно 1.3 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-30 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-12-29
status: OPEN
opened: 2026-12-29 20:20 МСК — video-watchdog
сервер за 2026-12-29: disk-low. свободно 2.2 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-29
status: RESOLVED
opened: 2026-12-29 16:10 МСК — video-watchdog
сервер за 2026-12-29: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-29 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-12-29
status: OPEN
opened: 2026-12-29 08:15 МСК — summary-watchdog
Карточка за 2026-12-29 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-12-29` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] video-disk-2026-12-29
status: RESOLVED
opened: 2026-12-29 03:00 МСК — video-watchdog
сервер за 2026-12-29: disk-low. свободно 1.2 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-29 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-12-28
status: OPEN
opened: 2026-12-28 20:20 МСК — video-watchdog
сервер за 2026-12-28: disk-low. свободно 2.6 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-28
status: RESOLVED
opened: 2026-12-28 18:10 МСК — video-watchdog
сервер за 2026-12-28: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-28 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-weekly-2026-12-27
status: OPEN
opened: 2026-12-27 22:30 МСК — video-watchdog
weekly за 2026-12-27: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [OPEN] video-disk-2026-12-21
status: OPEN
opened: 2026-12-21 21:10 МСК — video-watchdog
сервер за 2026-12-21: disk-low. свободно 2.5 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] video-weekly-2026-12-20
status: OPEN
opened: 2026-12-20 22:30 МСК — video-watchdog
weekly за 2026-12-20: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [OPEN] video-disk-2026-12-20
status: OPEN
opened: 2026-12-20 21:10 МСК — video-watchdog
сервер за 2026-12-20: disk-low. свободно 2.7 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] video-reel-2026-12-16
status: OPEN
opened: 2026-12-16 09:30 МСК — video-watchdog
reel за 2026-12-16: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-disk-2026-12-16
status: OPEN
opened: 2026-12-16 08:20 МСК — video-watchdog
сервер за 2026-12-16: disk-low. свободно 2.6 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-16
status: RESOLVED
opened: 2026-12-16 03:00 МСК — video-watchdog
сервер за 2026-12-16: disk-low. свободно 1.1 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-16 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-15
status: OPEN
opened: 2026-12-15 21:00 МСК — video-watchdog
reel-evening за 2026-12-15: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-15
status: OPEN
opened: 2026-12-15 09:30 МСК — video-watchdog
reel за 2026-12-15: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-disk-2026-12-15
status: OPEN
opened: 2026-12-15 08:20 МСК — video-watchdog
сервер за 2026-12-15: disk-low. свободно 2.9 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-15
status: RESOLVED
opened: 2026-12-15 03:00 МСК — video-watchdog
сервер за 2026-12-15: disk-low. свободно 1.3 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-15 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-14
status: OPEN
opened: 2026-12-14 21:00 МСК — video-watchdog
reel-evening за 2026-12-14: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-14
status: OPEN
opened: 2026-12-14 09:30 МСК — video-watchdog
reel за 2026-12-14: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-disk-2026-12-14
status: OPEN
opened: 2026-12-14 09:30 МСК — video-watchdog
сервер за 2026-12-14: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-12-14
status: RESOLVED
opened: 2026-12-14 03:00 МСК — video-watchdog
сервер за 2026-12-14: disk-low. свободно 1.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-14 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-13
status: OPEN
opened: 2026-12-13 21:00 МСК — video-watchdog
reel-evening за 2026-12-13: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-13
status: OPEN
opened: 2026-12-13 20:20 МСК — video-watchdog
reel за 2026-12-13: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-weekly-2026-12-13
status: OPEN
opened: 2026-12-13 20:20 МСК — video-watchdog
weekly за 2026-12-13: cron-missed. в video.log нет строки «weekly 2026-12-13» — cron не стартовал
Что сделать:
- `crontab -l | grep -n weekly` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && ./weekly/weekly.sh"`

## [OPEN] video-disk-2026-12-13
status: OPEN
opened: 2026-12-13 20:20 МСК — video-watchdog
сервер за 2026-12-13: disk-low. свободно 2.3 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-weekly-2026-12-13
status: RESOLVED
opened: 2026-12-13 18:20 МСК — video-watchdog
weekly за 2026-12-13: cron-missed. в video.log нет строки «weekly 2026-12-13» — cron не стартовал
Что сделать:
- `crontab -l | grep -n weekly` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && ./weekly/weekly.sh"`

resolved: 2026-12-13 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-12-13
status: RESOLVED
opened: 2026-12-13 10:10 МСК — video-watchdog
сервер за 2026-12-13: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-13 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-reel-2026-12-13
status: RESOLVED
opened: 2026-12-13 09:30 МСК — video-watchdog
reel за 2026-12-13: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

resolved: 2026-12-13 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-12-13
status: RESOLVED
opened: 2026-12-13 03:00 МСК — video-watchdog
сервер за 2026-12-13: disk-low. свободно 1.5 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-13 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-12
status: OPEN
opened: 2026-12-12 21:00 МСК — video-watchdog
reel-evening за 2026-12-12: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-disk-2026-12-12
status: OPEN
opened: 2026-12-12 11:50 МСК — video-watchdog
сервер за 2026-12-12: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] video-reel-2026-12-12
status: OPEN
opened: 2026-12-12 09:30 МСК — video-watchdog
reel за 2026-12-12: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [RESOLVED] video-disk-2026-12-12
status: RESOLVED
opened: 2026-12-12 03:00 МСК — video-watchdog
сервер за 2026-12-12: disk-low. свободно 1.6 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-12 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-11
status: OPEN
opened: 2026-12-11 21:00 МСК — video-watchdog
reel-evening за 2026-12-11: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-disk-2026-12-11
status: OPEN
opened: 2026-12-11 19:30 МСК — video-watchdog
сервер за 2026-12-11: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] video-reel-2026-12-11
status: OPEN
opened: 2026-12-11 09:30 МСК — video-watchdog
reel за 2026-12-11: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [RESOLVED] video-disk-2026-12-11
status: RESOLVED
opened: 2026-12-11 03:00 МСК — video-watchdog
сервер за 2026-12-11: disk-low. свободно 2.6 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-11 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-12-10
status: OPEN
opened: 2026-12-10 22:50 МСК — video-watchdog
сервер за 2026-12-10: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [OPEN] video-reel-evening-2026-12-10
status: OPEN
opened: 2026-12-10 21:00 МСК — video-watchdog
reel-evening за 2026-12-10: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-10
status: OPEN
opened: 2026-12-10 09:30 МСК — video-watchdog
reel за 2026-12-10: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-evening-2026-12-09
status: OPEN
opened: 2026-12-09 21:00 МСК — video-watchdog
reel-evening за 2026-12-09: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-09
status: OPEN
opened: 2026-12-09 20:20 МСК — video-watchdog
reel за 2026-12-09: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [RESOLVED] video-reel-2026-12-09
status: RESOLVED
opened: 2026-12-09 09:30 МСК — video-watchdog
reel за 2026-12-09: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

resolved: 2026-12-09 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-08
status: OPEN
opened: 2026-12-08 21:00 МСК — video-watchdog
reel-evening за 2026-12-08: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-08
status: OPEN
opened: 2026-12-08 20:20 МСК — video-watchdog
reel за 2026-12-08: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [RESOLVED] video-reel-2026-12-08
status: RESOLVED
opened: 2026-12-08 09:30 МСК — video-watchdog
reel за 2026-12-08: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

resolved: 2026-12-08 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-evening-2026-12-07
status: OPEN
opened: 2026-12-07 21:00 МСК — video-watchdog
reel-evening за 2026-12-07: build-failed. ролик не собран, rc=2
Что сделать:
- найди «не собран» в video.log, исправь причину, перезапусти в tmux

## [OPEN] video-reel-2026-12-07
status: OPEN
opened: 2026-12-07 20:20 МСК — video-watchdog
reel за 2026-12-07: cron-missed. в video.log нет строки «reel 2026-12-07» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel ./reel/daily.sh"`

## [RESOLVED] video-reel-2026-12-07
status: RESOLVED
opened: 2026-12-07 11:50 МСК — video-watchdog
reel за 2026-12-07: cron-missed. в video.log нет строки «reel 2026-12-07» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel ./reel/daily.sh"`

resolved: 2026-12-07 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-12-06
status: RESOLVED
opened: 2026-12-06 18:20 МСК — video-watchdog
сервер за 2026-12-06: disk-low. свободно 2.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-12-06 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-11-29
status: OPEN
opened: 2026-11-29 18:30 МСК — video-watchdog
сервер за 2026-11-29: disk-low. свободно 2.9 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-11-28
status: RESOLVED
opened: 2026-11-28 09:50 МСК — video-watchdog
сервер за 2026-11-28: disk-low. свободно 3.0 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-28 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-11-28
status: RESOLVED
opened: 2026-11-28 03:00 МСК — video-watchdog
сервер за 2026-11-28: disk-low. свободно 2.7 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-28 08:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-disk-2026-11-27
status: OPEN
opened: 2026-11-27 20:20 МСК — video-watchdog
сервер за 2026-11-27: disk-low. свободно 2.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

## [RESOLVED] video-disk-2026-11-27
status: RESOLVED
opened: 2026-11-27 08:20 МСК — video-watchdog
сервер за 2026-11-27: disk-low. свободно 2.7 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-27 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-11-27
status: RESOLVED
opened: 2026-11-27 07:00 МСК — video-watchdog
сервер за 2026-11-27: disk-low. свободно 2.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-27 08:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-11-21
status: RESOLVED
opened: 2026-11-21 08:15 МСК — summary-watchdog
Карточка за 2026-11-21 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-11-21` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-11-21 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-disk-2026-11-20
status: RESOLVED
opened: 2026-11-20 10:50 МСК — video-watchdog
сервер за 2026-11-20: disk-low. свободно 2.8 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-20 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-weekly-2026-11-08
status: OPEN
opened: 2026-11-08 22:30 МСК — video-watchdog
weekly за 2026-11-08: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [RESOLVED] video-disk-2026-11-08
status: RESOLVED
opened: 2026-11-08 18:10 МСК — video-watchdog
сервер за 2026-11-08: disk-low. свободно 2.9 ГБ
Что сделать:
- освободи место: `du -xh /root --max-depth=2 | sort -h | tail -20`; `video/cleanup.sh`; не трогать video/reel/cache/tts, /root/tts-models, data/

resolved: 2026-11-08 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-11-07
status: RESOLVED
opened: 2026-11-07 08:15 МСК — summary-watchdog
resolved: 2026-11-07 10:15 МСК — Antigravity/Mac: собрана обложка через build-covers.py (Codex на VPS), перегенерированы news/2026-11-07.html и news.html. В Telegram-канале @NPZmap (пост 1253) и зеркале @npz_karta_online (пост 746) обложка обновлена через editMessageMedia.
Карточка за 2026-11-07 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-11-07` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [OPEN] video-reel-evening-2026-11-04
status: OPEN
opened: 2026-11-04 22:30 МСК — video-watchdog
reel-evening за 2026-11-04: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [OPEN] video-weekly-2026-11-01
status: OPEN
opened: 2026-11-01 22:30 МСК — video-watchdog
weekly за 2026-11-01: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [RESOLVED] video-reel-evening-2026-10-27
status: RESOLVED
opened: 2026-10-27 19:30 МСК — video-watchdog
reel-evening за 2026-10-27: cron-missed. в video.log нет строки «reel-evening 2026-10-27» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

resolved: 2026-10-27 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-reel-evening-2026-10-26
status: RESOLVED
opened: 2026-10-26 20:20 МСК — video-watchdog
reel-evening за 2026-10-26: cron-missed. в video.log нет строки «reel-evening 2026-10-26» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

resolved: 2026-10-26 21:40 МСК — ролик вышел (авто, video-watchdog)
## [RESOLVED] video-reel-evening-2026-10-26
status: RESOLVED
opened: 2026-10-26 19:30 МСК — video-watchdog
reel-evening за 2026-10-26: cron-missed. в video.log нет строки «reel-evening 2026-10-26» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

resolved: 2026-10-26 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-weekly-2026-10-25
status: OPEN
opened: 2026-10-25 22:30 МСК — video-watchdog
weekly за 2026-10-25: no-result. дедлайн прошёл, .uploaded нет, процессов нет
Что сделать:
- `tail -80 agents/logs/video.log`; проверь `df -h /`, `ls video/out`, замок /var/lock/npz-video.lock

## [OPEN] video-reel-evening-2026-10-25
status: OPEN
opened: 2026-10-25 20:20 МСК — video-watchdog
reel-evening за 2026-10-25: cron-missed. в video.log нет строки «reel-evening 2026-10-25» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

## [RESOLVED] video-reel-evening-2026-10-25
status: RESOLVED
opened: 2026-10-25 19:30 МСК — video-watchdog
reel-evening за 2026-10-25: cron-missed. в video.log нет строки «reel-evening 2026-10-25» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

resolved: 2026-10-25 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-reel-evening-2026-10-24
status: RESOLVED
opened: 2026-10-24 19:30 МСК — video-watchdog
reel-evening за 2026-10-24: cron-missed. в video.log нет строки «reel-evening 2026-10-24» — cron не стартовал
Что сделать:
- `crontab -l | grep -n daily.sh` — строка на месте? `systemctl status cron`, `grep CRON /var/log/syslog | tail`
- запусти вручную в tmux (без pty рендер падает): `tmux new -d -s v "cd /root/npz-tactical-map/video && REEL_KIND=reel-evening ./reel/daily.sh"`

resolved: 2026-10-24 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] video-reel-2026-10-12
status: OPEN
opened: 2026-10-12 20:20 МСК — video-watchdog
reel за 2026-10-12: audit-failed. audit FAIL: длительность 21.0 с вне 30–60
audit FAIL: длительность 21.45 с вне 30–60
Что сделать:
- прочитай в video.log блок «audit» за 2026-10-12: если мало ударов (тихая ночь) — решить, нужен ли ролик
- иначе чини причину (озвучка/клипы/длительность) и перезапусти `REEL_KIND=reel ./reel/daily.sh 2026-10-12` в tmux

## [OPEN] video-reel-evening-2026-10-12
status: OPEN
opened: 2026-10-12 20:20 МСК — video-watchdog
reel-evening за 2026-10-12: audit-failed. audit FAIL: длительность 21.45 с вне 30–60
audit FAIL: длительность 19.77 с вне 30–60
Что сделать:
- прочитай в video.log блок «audit» за 2026-10-12: если мало ударов (тихая ночь) — решить, нужен ли ролик
- иначе чини причину (озвучка/клипы/длительность) и перезапусти `REEL_KIND=reel-evening ./reel/daily.sh 2026-10-12` в tmux

## [RESOLVED] video-reel-evening-2026-10-12
status: RESOLVED
opened: 2026-10-12 19:50 МСК — video-watchdog
reel-evening за 2026-10-12: audit-failed. audit FAIL: длительность 21.45 с вне 30–60
audit FAIL: длительность 19.77 с вне 30–60
Что сделать:
- прочитай в video.log блок «audit» за 2026-10-12: если мало ударов (тихая ночь) — решить, нужен ли ролик
- иначе чини причину (озвучка/клипы/длительность) и перезапусти `REEL_KIND=reel-evening ./reel/daily.sh 2026-10-12` в tmux

resolved: 2026-10-12 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-reel-2026-10-12
status: RESOLVED
opened: 2026-10-12 09:50 МСК — video-watchdog
reel за 2026-10-12: audit-failed. audit FAIL: длительность 21.0 с вне 30–60
audit FAIL: длительность 21.45 с вне 30–60
Что сделать:
- прочитай в video.log блок «audit» за 2026-10-12: если мало ударов (тихая ночь) — решить, нужен ли ролик
- иначе чини причину (озвучка/клипы/длительность) и перезапусти `REEL_KIND=reel ./reel/daily.sh 2026-10-12` в tmux

resolved: 2026-10-12 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] video-reel-2026-10-11
status: RESOLVED
opened: 2026-10-11 10:11 МСК — video-watchdog
reel за 2026-10-11: audit-failed. audit FAIL: длительность 14.06 с вне 30–60
audit FAIL: длительность 14.37 с вне 30–60
Что сделать:
- прочитай в video.log блок «audit» за 2026-10-11: если мало ударов (тихая ночь) — решить, нужен ли ролик
- иначе чини причину (озвучка/клипы/длительность) и перезапусти `REEL_KIND=reel ./reel/daily.sh 2026-10-11` в tmux

resolved: 2026-10-11 11:50 МСК — ролик вышел (авто, video-watchdog)
## [RESOLVED] card-missing-2026-10-01
status: RESOLVED
opened: 2026-10-01 08:15 МСК — summary-watchdog
На живом /news НЕТ карточки-сводки за 2026-10-01.
Что сделать:
- если в data/strikes.json уже есть удары за 2026-10-01 → `python3 agents/gen-news.py` + git-sync + деплой;
- если ударов за 2026-10-01 нет → прогони сборщик strikes (agents/update-prompt-strikes.md) за эту дату, затем gen-news;
- проверь https://npz-tactical-map.vercel.app/news

resolved: 2026-10-01 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-09-19
status: RESOLVED
opened: 2026-09-19 08:15 МСК — summary-watchdog
Карточка за 2026-09-19 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-19` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-09-19 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-09-16
status: RESOLVED
opened: 2026-09-16 08:15 МСК — summary-watchdog
Карточка за 2026-09-16 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-16` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-09-16 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-09-15
status: OPEN
opened: 2026-09-15 08:15 МСК — summary-watchdog
Карточка за 2026-09-15 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-15` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] cover-fallback-2026-09-10
status: RESOLVED
opened: 2026-09-10 08:15 МСК — summary-watchdog
Карточка за 2026-09-10 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-10` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-09-10 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-09-06
status: OPEN
opened: 2026-09-06 08:15 МСК — summary-watchdog
Карточка за 2026-09-06 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-06` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [OPEN] cover-fallback-2026-09-05
status: OPEN
opened: 2026-09-05 08:15 МСК — summary-watchdog
Карточка за 2026-09-05 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-05` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] cover-fallback-2026-09-03
status: RESOLVED
opened: 2026-09-03 08:15 МСК — summary-watchdog
Карточка за 2026-09-03 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-03` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-09-03 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-09-02
status: OPEN
opened: 2026-09-02 08:15 МСК — summary-watchdog
Карточка за 2026-09-02 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-02` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] cover-fallback-2026-09-01
status: RESOLVED
opened: 2026-09-01 08:15 МСК — summary-watchdog
Карточка за 2026-09-01 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-09-01` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-09-01 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-08-31
status: OPEN
opened: 2026-08-31 08:15 МСК — summary-watchdog
Карточка за 2026-08-31 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-31` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] cover-fallback-2026-08-30
status: RESOLVED
opened: 2026-08-30 08:15 МСК — summary-watchdog
Карточка за 2026-08-30 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-30` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-30 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-29
status: RESOLVED
opened: 2026-08-29 08:15 МСК — summary-watchdog
Карточка за 2026-08-29 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-29` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-29 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-26
status: RESOLVED
opened: 2026-08-26 08:15 МСК — summary-watchdog
Карточка за 2026-08-26 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-26` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-26 20:15 МСК — проблема исчезла (авто, сторож)
## [OPEN] cover-fallback-2026-08-25
status: OPEN
opened: 2026-08-25 08:15 МСК — summary-watchdog
Карточка за 2026-08-25 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-25` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

## [RESOLVED] cover-fallback-2026-08-24
status: RESOLVED
opened: 2026-08-24 08:15 МСК — summary-watchdog
Карточка за 2026-08-24 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-24` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-24 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-22
status: RESOLVED
opened: 2026-08-22 08:15 МСК — summary-watchdog
Карточка за 2026-08-22 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-22` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-22 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-19
status: RESOLVED
opened: 2026-08-19 08:15 МСК — summary-watchdog
Карточка за 2026-08-19 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-19` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-19 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-17
status: RESOLVED
opened: 2026-08-17 08:15 МСК — summary-watchdog
Карточка за 2026-08-17 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-17` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-17 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-15
status: RESOLVED
opened: 2026-08-15 08:16 МСК — summary-watchdog
Карточка за 2026-08-15 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-15` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.
resolved: 2026-08-18 05:55 МСК — ревизия: обложка на месте и не совпадает с og-image (заглушкой), самолечение отработало, тикет висел незакрытым

## [RESOLVED] cover-fallback-2026-08-07
status: RESOLVED
opened: 2026-08-07 08:15 МСК — summary-watchdog
Карточка за 2026-08-07 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-07` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.
resolved: 2026-08-18 05:55 МСК — ревизия: обложка на месте и не совпадает с og-image (заглушкой), самолечение отработало, тикет висел незакрытым

## [RESOLVED] cover-fallback-2026-08-04
status: RESOLVED
opened: 2026-08-04 08:15 МСК — summary-watchdog
Карточка за 2026-08-04 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-04` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-04 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-08-01
status: RESOLVED
opened: 2026-08-01 08:15 МСК — summary-watchdog
Карточка за 2026-08-01 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-08-01` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-08-01 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-07-26
status: RESOLVED
opened: 2026-07-26 08:15 МСК — summary-watchdog
Карточка за 2026-07-26 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-07-26` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.
resolved: 2026-08-18 05:55 МСК — ревизия: обложка на месте и не совпадает с og-image (заглушкой), самолечение отработало, тикет висел незакрытым

## [RESOLVED] cover-fallback-2026-07-25
status: RESOLVED
opened: 2026-07-25 08:15 МСК — summary-watchdog
Карточка за 2026-07-25 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-07-25` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.
resolved: 2026-08-18 05:55 МСК — ревизия: обложка на месте и не совпадает с og-image (заглушкой), самолечение отработало, тикет висел незакрытым

## [RESOLVED] card-missing-2026-07-23
status: RESOLVED
opened: 2026-07-23 08:16 МСК — summary-watchdog
На живом /news НЕТ карточки-сводки за 2026-07-23.
Что сделать:
- если в data/strikes.json уже есть удары за 2026-07-23 → `python3 agents/gen-news.py` + git-sync + деплой;
- если ударов за 2026-07-23 нет → прогони сборщик strikes (agents/update-prompt-strikes.md) за эту дату, затем gen-news;
- проверь https://npz-tactical-map.vercel.app/news

resolved: 2026-07-23 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] cover-fallback-2026-07-19
status: RESOLVED
opened: 2026-07-19 08:15 МСК — summary-watchdog
Карточка за 2026-07-19 на месте, но обложка = заглушка og-image. Обычно самолечение чинит само (Codex работает и на VPS, и на Маке); если висит — вероятно кончились image-кредиты Codex-воркспейса.
Что сделать:
- `python3 hermes/scripts/build-covers.py --dates 2026-07-19` (Codex-first) → `python3 agents/gen-news.py` → git-sync + деплой;
- если Codex «out of credits» — пополнить воркспейс, либо разово `NPZ_COVERS_ALLOW_OPENROUTER=1` при живом OpenRouter-ключе.

resolved: 2026-07-19 20:15 МСК — проблема исчезла (авто, сторож)
## [RESOLVED] card-missing-2026-07-12
status: RESOLVED
opened: 2026-07-12 08:15 МСК — summary-watchdog
resolved: 2026-07-12 11:55 МСК — Opus/Mac: причина — пайплайн пропустил пересборку (последний gen-news 00:55Z, до удара по Сызрани). Сгенерил обложку (Codex) + `gen-news.py` + деплой. Карточка за 12.07 живая.
На живом /news НЕТ карточки-сводки за 2026-07-12.
Что сделать:
- если в data/strikes.json уже есть удары за 2026-07-12 → `python3 agents/gen-news.py` + git-sync + деплой;
- если ударов за 2026-07-12 нет → прогони сборщик strikes (agents/update-prompt-strikes.md) за эту дату, затем gen-news;
- проверь https://npz-tactical-map.vercel.app/news

## [RESOLVED] fuel-voices-false-shrink-2026-08-19
status: RESOLVED
opened: 2026-08-19 07:10 МСК — npz-status: health.json overall=degraded, `fuel-voices.json` 327 -> 200 «усох»
resolved: 2026-08-19 08:30 МСК — ложная тревога, данные не терялись.
Разбор: все 167 выпавших записей имели `seen` в диапазоне 07.07–29.07, т.е. старше 21 дня —
это штатный TTL из `agents/update-prompt-voices.md` (плюс 40 новых цитат тем же прогоном).
`fuel-voices` — скользящее окно, а не накопительный архив, но 18.08 его завели в `ARCHIVES`
healthcheck'а вместе со `strikes.json`, где базой служит исторический максимум. Максимум
для окна с TTL недостижим по определению — тревога держалась бы вечно и глушила настоящие.
Фикс: `agents/healthcheck.py` — окна вынесены в `WINDOWS` и стерегутся ПОЛОМ (50 записей,
ловит обнуление вроде 11.07 96 -> 0), в максимумы не попадают; тест в `--selfcheck`.
