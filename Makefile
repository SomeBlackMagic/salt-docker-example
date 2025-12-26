RUN_ARGS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
ROOT_DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

$(shell (if [ ! -e $(ROOT_DIR)/var/.bash_history ]; then echo "" > ${ROOT_DIR}/var/.bash_history; fi))

#$(shell (touch ${ROOT_DIR}/var/.bash_history))

install: build bundle-deps-install

build:
	docker compose build --pull

bundle-deps-install:
	docker compose run --rm -it salt salt-bundle project install

bundle-deps-update:
	docker compose run --rm -it salt salt-bundle project update

shell:
	docker compose run --rm -it salt bash

run-chain:
	docker compose run --rm -it salt salt-ssh "*" state.apply chain.run