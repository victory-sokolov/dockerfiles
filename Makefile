.PHONY: install

install:
	@set -e; \
	command -v fzf >/dev/null || { printf '%s\n' 'Install fzf to use make install.' >&2; exit 1; }; \
	files=$$(git ls-files -- ':(glob)**/Dockerfile' ':(glob)**/Dockerfile.*' \
		':(glob)**/compose.y*ml' ':(glob)**/docker-compose*.y*ml'); \
	file=$$(printf '%s\n' "$$files" | fzf --no-multi --prompt='Install images > ') || { \
		status=$$?; \
		case "$$status" in 1|130) exit 0 ;; *) exit "$$status" ;; esac; \
	}; \
	[ -n "$$file" ] || exit 0; \
	command -v docker >/dev/null || { printf '%s\n' 'Install Docker to use make install.' >&2; exit 1; }; \
	directory=$$(dirname "$$file"); \
	filename=$${file##*/}; \
	cd "$$directory"; \
	case "$$filename" in \
		Dockerfile|Dockerfile.*) \
			name=$$(printf '%s' "$$directory" | tr / -); \
			if [ "$$name" = . ]; then name=root; fi; \
			tag=latest; \
			if [ "$$filename" != Dockerfile ]; then tag=$${filename#Dockerfile.}; fi; \
			docker build -f "$$filename" -t "dockerfiles/$$name:$$tag" . ;; \
		*) \
			docker compose -f "$$filename" pull --ignore-buildable; \
			docker compose -f "$$filename" build ;; \
	esac
