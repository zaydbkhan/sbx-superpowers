# Custom sbx template: OpenCode + Superpowers + DeepSeek V4 Flash default
# Build:  docker build -t ghcr.io/YOU/opencode-superpowers:latest --push .
# Run:    sbx run opencode --template ghcr.io/YOU/opencode-superpowers:latest

FROM docker.io/docker/sandbox-templates:opencode-docker

USER root

# Install Superpowers as a standalone npm package (the OpenCode-supported
# install path, per obra/superpowers/.opencode/INSTALL.md) into a shared
# location outside $HOME so it survives regardless of how the sandbox
# mounts/rewrites the agent's home directory at runtime.
RUN mkdir -p /opt/superpowers-install \
    && npm install superpowers@git+https://github.com/obra/superpowers.git \
       --prefix /opt/superpowers-install \
    && ln -s /opt/superpowers-install/node_modules/superpowers /opt/superpowers \
    && chown -R agent:agent /opt/superpowers-install /opt/superpowers

# Bake in the default OpenCode config: loads the Superpowers plugin from
# /opt/superpowers and defaults model + small_model to DeepSeek V4 Flash
# served through OpenCode Zen (opencode/deepseek-v4-flash) — no separate
# DeepSeek API key needed, just your existing OpenCode auth.
COPY opencode.json /opt/opencode/opencode.json
RUN chown -R agent:agent /opt/opencode
ENV OPENCODE_CONFIG=/opt/opencode/opencode.json

USER agent
