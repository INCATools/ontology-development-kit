CACHE=

VERSION=v1.7
ARCH=linux/$(shell uname -m | sed 's/x86_64/amd64/')
PLATFORMS=linux/amd64,linux/arm64
BUILD_DATE=$(shell date -Iseconds)

build:
	docker build $(CACHE) --platform $(ARCH) -f Dockerfile \
	    --build-arg ODK_VERSION=$(VERSION) \
	    --build-arg BUILD_DATE=$(BUILD_DATE) \
	    -t obolibrary/odkbuild:latest \
	    ../..

build-no-cache:
	$(MAKE) build CACHE=--no-cache

publish-multiarch:
	docker buildx build $(CACHE) --platform $(PLATFORMS) -f Dockerfile \
		--build-arg ODK_VERSION=$(VERSION) \
		--build-arg BUILD_DATE=$(BUILD_DATE) \
		-t obolibrary/odkbuild:latest --push \
		../..
