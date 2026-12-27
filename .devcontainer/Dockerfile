# Container für Claude Code auf dem Laptop: Godot für die Prüfläufe und Python für die
# Skripte in tools/. Gespielt und getestet wird mit dem Godot-Editor auf dem Laptop selbst.
# Neue Godot-Fassung: GODOT_VERSION und GODOT_SHA512 ändern - die Prüfsumme steht in
# SHA512-SUMS.txt neben dem Download -, dann in VS Code „Dev Containers: Rebuild Container“.
FROM mcr.microsoft.com/devcontainers/base:noble

ARG GODOT_VERSION=4.7.2-stable
ARG GODOT_SHA512=9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65

# rsync für die Prüfkopie, xvfb und Mesa für Bilder ohne Bildschirm, Pillow und numpy für tools/
RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		ca-certificates curl git rsync unzip \
		xvfb xauth fontconfig libgl1 libgl1-mesa-dri libegl1 \
		libdbus-1-3 libx11-6 libxcursor1 libxext6 libxi6 libxinerama1 libxkbcommon0 libxrandr2 libxrender1 \
		python3 python3-numpy python3-pil \
	&& rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /tmp/godot.zip "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/Godot_v${GODOT_VERSION}_linux.x86_64.zip" \
	&& echo "${GODOT_SHA512}  /tmp/godot.zip" | sha512sum -c - \
	&& unzip -q /tmp/godot.zip -d /tmp/godot \
	&& install -m 755 "/tmp/godot/Godot_v${GODOT_VERSION}_linux.x86_64" /usr/local/bin/godot \
	&& rm -rf /tmp/godot /tmp/godot.zip
ENV GODOT=/usr/local/bin/godot

# Hier liegt die Anmeldung bei Claude. Der Ordner muss vscode gehören, bevor das Volume dazukommt.
RUN install -d -o vscode -g vscode /home/vscode/.claude
