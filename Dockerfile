FROM mambaorg/micromamba:latest

# Switch to root to handle system setup
USER root
RUN apt-get update && apt-get install -y \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Create environment and install dependencies
# Note: We install openmmdl from conda-forge as you requested
RUN micromamba create -n openmmdl_env -c conda-forge \
    python=3.12 \
    openmmdl \
    -y

# Ensure the environment is activated for subsequent RUN commands
ARG MAMBA_DOCKERFILE_LOGLEVEL=version
ENV PATH="/opt/conda/envs/openmmdl_env/bin:$PATH"

# Copy your local files
COPY . /app

# Pin nglview to 3.1.4 (matches nglview-js-widgets 3.1.5 bundled by JupyterLab 4)
# and setuptools to 69.5.1 (required by nglview 3.1.4)
RUN /opt/conda/envs/openmmdl_env/bin/pip install "setuptools==69.5.1" "nglview==3.1.4"

# Install the local package
# Using the absolute path to the env's pip ensures it lands in the right spot
RUN /opt/conda/envs/openmmdl_env/bin/pip install .

# Switch back to the micromamba user for safety
USER $MAMBA_USER

# Default command
CMD ["/bin/bash"]