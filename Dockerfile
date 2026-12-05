FROM ubuntu:26.04

# Set labels for container metadata
LABEL maintainer="Michael VanLoon <michaelv9876@gmail.com>"
LABEL description="Lightweight C/C++ builder container with clang-22, cmake, and testing frameworks"

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install development tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Core build tools
    build-essential \
    clang-22 \
    clang++-22 \
    clang-tidy-22 \
    clang-format-22 \
    clang-tools-22 \
    llvm-22 \
    libstdc++-16-dev \
    make \
    cmake \
    \
    # Testing frameworks
    libgtest-dev \
    libgmock-dev \
    \
    # LLVM sanitizers (ASan, TSan, UBSan, etc.)
    libclang-rt-22-dev \
    \
    # Additional utilities
    git \
    curl \
    wget \
    pkg-config \
    ca-certificates \
    \
    # Cleanup apt indexes and package caches in this layer
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean \
    && rm -rf /var/cache/apt/archives/*

# Default unversioned tool names + coverage helpers (llvm-cov / gcov).
# llvm-22 installs under /usr/lib/llvm-22/bin/; expose llvm-cov on PATH and
# make `gcov` invoke `llvm-cov gcov` so Clang .gcda merges work without
# callers hunting versioned binaries.
RUN update-alternatives --install /usr/bin/clang clang /usr/bin/clang-22 100 && \
    update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-22 100 && \
    update-alternatives --install /usr/bin/clang-tidy clang-tidy /usr/bin/clang-tidy-22 100 && \
    update-alternatives --install /usr/bin/clang-format clang-format /usr/bin/clang-format-22 100 && \
    update-alternatives --install /usr/bin/cc cc /usr/bin/clang 100 && \
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/clang++ 100 && \
    printf '%s\n' '#!/bin/sh' 'exec /usr/lib/llvm-22/bin/llvm-cov gcov "$@"' \
      > /usr/local/bin/llvm-gcov && \
    chmod +x /usr/local/bin/llvm-gcov && \
    ln -sf /usr/lib/llvm-22/bin/llvm-cov /usr/local/bin/llvm-cov && \
    update-alternatives --install /usr/bin/gcov gcov /usr/local/bin/llvm-gcov 100 && \
    update-alternatives --install /usr/bin/llvm-cov llvm-cov /usr/local/bin/llvm-cov 100 && \
    update-alternatives --set gcov /usr/local/bin/llvm-gcov && \
    update-alternatives --set llvm-cov /usr/local/bin/llvm-cov

# Set working directory
WORKDIR /workspace

# Default command
CMD ["/bin/bash"]
