
# Building docker image
VERSION = $(shell sed -n 's/^ENV ROBOT=//p' Dockerfile)
IM=obolibrary/robot
BUILD_DATE=$(shell date -Iseconds)
BUILD_REVISION=$(shell git rev-parse HEAD)

CACHE=

ARCH=linux/$(shell uname -m | sed 's/x86_64/amd64/')
PLATFORMS=linux/amd64,linux/arm64

build:
	docker build $(CACHE) --platform $(ARCH) \
	    --build-arg BUILD_DATE=$(BUILD_DATE) \
	    --build-arg BUILD_REVISION=$(BUILD_REVISION) \
	    -t $(IM):$(VERSION) -t $(IM):latest \
	    .

build-no-cache:
	$(MAKE) build CACHE=--no-cache

clean:
	docker kill $(IM) || echo not running
	docker rm $(IM) || echo not made

publish-no-build:
	docker push $(IM):$(VERSION)
	docker push $(IM):latest

publish: build
	$(MAKE) publish-no-build

publish-multiarch:
	docker buildx build $(CACHE) --push --platform $(PLATFORMS) \
	    --build-arg BUILD_DATE=$(BUILD_DATE) \
	    --build-arg BUILD_REVISION=$(BUILD_REVISION) \
	    -t $(IM):$(VERSION) -t $(IM):latest \
	    .
