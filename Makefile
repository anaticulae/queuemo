.PHONY: docker-build docker-run build clean

VERSION := $(shell \
	git describe --tags --exact-match HEAD 2>/dev/null \
	|| git rev-parse --short HEAD 2>/dev/null \
	|| echo "latest")
CURDIR := $(CURDIR)

NAME = queuemo
IMAGE := $(NAME):$(VERSION)
IMAGE_NAME := ghcr.io/anaticulae/$(IMAGE)
IMAGE_NAME_PROD := ghcr.io/anaticulae/$(NAME)-prod:$(VERSION)
IMAGE_NAME_PROD_CURRENT := ghcr.io/anaticulae/$(NAME)-prod:current
IMAGE_NAME_SMOKE := ghcr.io/anaticulae/$(NAME)-smoke:$(VERSION)

docker-build:
	docker build -t $(IMAGE_NAME) .

docker-build-prod:
	docker build -f env/prod/Dockerfile \
		-t $(IMAGE_NAME_PROD) \
		-t $(IMAGE_NAME_PROD_CURRENT) \
		.

docker-build-smoke: docker-build-prod
	docker build -f env/smoke/Dockerfile -t $(IMAGE_NAME_SMOKE) .

docker-upload: docker-build
	docker push $(IMAGE_NAME)

docker-upload-prod: docker-build-prod
	docker push $(IMAGE_NAME_PROD)

docker-doctest: docker-build
	docker run\
		-v $(CURDIR):/var/workdir \
		$(IMAGE_NAME) \
		"baw test docs"

docker-fasttest: docker-decrypt
	docker run\
		-v $(CURDIR):/var/workdir \
		-v /tmp/queuemo:/tmp/queuemo \
		$(IMAGE_NAME) \
		"baw test fast"

docker-longtest: docker-decrypt
	docker run\
		-v $(CURDIR):/var/workdir \
		-v /tmp/queuemo:/tmp/queuemo \
		$(IMAGE_NAME) \
		"baw test long"

docker-alltest: docker-decrypt
	docker run\
		-v $(CURDIR):/var/workdir \
		-v /tmp/queuemo:/tmp/queuemo \
		$(IMAGE_NAME) \
		"baw test generate -n4 && baw test all"

docker-nightly: docker-decrypt
	docker run\
		-v $(CURDIR):/var/workdir \
		-v /tmp/queuemo:/tmp/queuemo \
		$(IMAGE_NAME) \
		"baw test generate -n4 && baw test nightly"

docker-lint: docker-build
	docker run\
		-v $(CURDIR):/var/workdir \
		$(IMAGE_NAME) \
		"baw lint all"

docker-decrypt: docker-build
	docker run\
		-v $(CURDIR):/var/workdir \
		-v /tmp/queuemo:/tmp/queuemo \
		-e HOVERPOWER_STORE=/var/workdir/hoverpower/repo \
		-e HOVERPOWER_SECRET \
		$(IMAGE_NAME) \
		"powerdownload && powerdecrypt"

docker-release: docker-build
	@if git describe --exact-match --tags HEAD >/dev/null 2>&1; then\
		echo "Current commit is already tagged. Skipping release."; \
	else \
		docker run \
			-v $(CURDIR):/var/workdir \
			-e GH_TOKEN \
			$(IMAGE_NAME) \
			"baw release --no_test --no_linter"; \
	fi

docker-run-prod: docker-build-prod
	docker run\
		$(IMAGE_NAME_PROD) \
		"worker"

docker-run-smoke: docker-build-smoke
	docker run\
		-v $(CURDIR):/data/hoverpower/repo \
		-e HOVERPOWER_SECRET \
		-e JOBS=10 \
		-e RUNTIME=5 \
		-e WORKER=1 \
		-p 8080:8080 \
		$(IMAGE_NAME_SMOKE)
