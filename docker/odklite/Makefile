
# Building docker image
VERSION = "v1.2.30"
IM=obolibrary/odklite
TAGS_OPTION=-t $(IM):$(VERSION) -t $(IM):latest
BUILD_DATE=$(shell date -Iseconds)
BUILD_REVISION=$(shell git rev-parse HEAD)

CACHE=

ARCH=linux/$(shell uname -m | sed 's/x86_64/amd64/')
PLATFORMS=linux/amd64,linux/arm64

build:
	docker build $(CACHE) --platform $(ARCH) -f Dockerfile \
	    --build-arg ODK_VERSION=$(VERSION) \
	    --build-arg BUILD_DATE=$(BUILD_DATE) \
	    --build-arg BUILD_REVISION=$(BUILD_REVISION) \
	    $(TAGS_OPTION) \
	    ../..

build-no-cache:
	$(MAKE) build CACHE=--no-cache

publish-no-build:
	docker push $(IM):$(VERSION)
	docker push $(IM):latest

publish: build
	$(MAKE) publish-no-build

publish-multiarch:
	docker buildx build $(CACHE) --push --platform $(PLATFORMS) -f Dockerfile \
	    --build-arg ODK_VERSION=$(VERSION) \
	    --build-arg BUILD_DATE=$(BUILD_DATE) \
	    --build-arg BUILD_REVISION=$(BUILD_REVISION) \
	    $(TAGS_OPTION) \
	    ../..
