SHELL := bash

PAGES := $(shell echo template/*.md.tt)
PAGES := $(PAGES:template/%.tt=%)
IMAGE := yaml-spec-wiki-build-docker-image
DOCKER_RUN := docker run --rm -it -v $(PWD):/host $(IMAGE)

all: $(PAGES)

%.md: template/%.md.tt template/* .docker-build
	$(DOCKER_RUN) make D-$@

D-%.md: template/%.md.tt template/*
	tt-render --path=template:. $(<:template/%=%) > $(@:D-%=%)
	chown --reference=. $(@:D-%=%)

docker-shell: .docker-build
	$(DOCKER_RUN) /bin/bash

.docker-build: Dockerfile
	docker build --tag $(IMAGE) .
	touch $@

clean:
	rm -f .docker-build

