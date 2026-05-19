# Usage

## Check environment

```bash
./scripts/status.sh
```

## Build client

```bash
./scripts/build.sh
```

## Run client

```bash
./scripts/run.sh 127.0.0.1 2000 10
```

## Custom CARLA root

```bash
export CARLA_ROOT=/home/carlagx/carla-build/carla
./scripts/build.sh
```

## Edit client behavior

Modify:

```text
src/main.cpp
```

Then rebuild:

```bash
./scripts/build.sh
```
