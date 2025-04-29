ARG RUBY_VERSION=3.4.2
FROM ruby:${RUBY_VERSION}-slim

# Install dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libpq-dev libvips pkg-config curl \
    nodejs npm sqlite3 libyaml-dev && \
    npm install -g yarn && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /workspace

# Configure bundler
ENV BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_JOBS=4 \
    BUNDLE_RETRY=3

# Use a non-root user
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME

# Set up shell history
RUN mkdir -p /home/$USERNAME/.local/share/bash-history \
    && touch /home/$USERNAME/.local/share/bash-history/bash_history \
    && chown -R $USERNAME:$USERNAME /home/$USERNAME

# Switch to non-root user for subsequent commands
USER $USER_UID:$USER_GID 