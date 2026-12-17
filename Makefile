VER:=$(shell git describe --tags --always --dirty)
GO?=go
GOBIN:=$(or $(shell $(GO) env GOBIN), $(shell $(GO) env GOPATH)/bin)
GOOPTS=-trimpath -mod=readonly -ldflags "-X main.version=$(VER:v%=%) -s -w -buildid="
GOINSTALL=$(GO) install
GOMOD=$(GO) mod
GOFMT=$(GO) fmt
GOTEST=$(GO) test $(GOOPTS)
GOBUILD=$(GO) build $(GOOPTS)
GOLICENSES=$(GOBIN)/go-licenses

.PHONY: all
all:
	@$(MAKE) format
	@$(MAKE) build
	@$(MAKE) license

.PHONY: dir
dir:
	@mkdir -p bin

.PHONY: mod
mod:
	$(GOMOD) download
	$(GOINSTALL) github.com/google/go-licenses@latest

.PHONY: format
format:
	$(GOFMT) ./...

.PHONY: build/linux/armv7
build/linux/armv7: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 $(GOBUILD) -o bin/go-lg-linux-$(VER:v%=%)-armv7

.PHONY: build/linux/arm64
build/linux/arm64: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 $(GOBUILD) -o bin/go-lg-linux-$(VER:v%=%)-arm64

.PHONY: build/linux/386
build/linux/386: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=386 $(GOBUILD) -o bin/go-lg-linux-$(VER:v%=%)-386

.PHONY: build/linux/amd64
build/linux/amd64: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 $(GOBUILD) -o bin/go-lg-linux-$(VER:v%=%)-amd64

.PHONY: build/linux
build/linux: build/linux/armv7 build/linux/arm64 build/linux/386 build/linux/amd64

.PHONY: build
build: build/linux

.PHONY: license
license: dir mod
	@cp NOTICE bin/NOTICE
	@cp LICENSE bin/LICENSE
	@rm -rf bin/licenses bin/third-party-licenses.zip
	$(GOLICENSES) save . --ignore github.com/CHTJonas/go-lg --save_path bin/licenses
	(cd bin/licenses && zip -r ../third-party-licenses.zip . -i '*/LICENSE' '*/LICENSE.*' '*/NOTICE' '*/NOTICE.*' '*/COPYING' '*/COPYING.*')
	@rm -rf bin/licenses

.PHONY: clean
clean:
	@rm -rf bin
