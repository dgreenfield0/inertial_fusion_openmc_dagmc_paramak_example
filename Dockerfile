# Use Ubuntu 22.04 as base with explicit x86_64 platform
FROM --platform=linux/amd64 ubuntu:22.04

# Avoid prompts from apt
ENV DEBIAN_FRONTEND=noninteractive

# Set up a non-root user
ARG USERNAME=fusion
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    bzip2 \
    ca-certificates \
    git \
    vim \
    nano \
    curl \
    sudo \
    # X11 and graphics libraries required by gmsh and cadquery
    libglu1-mesa \
    libgl1-mesa-glx \
    libxcursor1 \
    libxinerama1 \
    libxrandr2 \
    libxi6 \
    libxft2 \
    libfontconfig1 \
    libx11-6 \
    libxext6 \
    libxrender1 \
    libxtst6 \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Switch to non-root user
USER $USERNAME
WORKDIR /home/$USERNAME

# Install Miniconda
RUN wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh \
    && bash miniconda.sh -b -p /home/$USERNAME/miniconda3 \
    && rm miniconda.sh

# Add conda to PATH
ENV PATH="/home/$USERNAME/miniconda3/bin:${PATH}"

# Initialize conda
RUN conda init bash

# Accept Anaconda Terms of Service
RUN conda config --set channel_priority flexible \
    && conda config --set always_yes true \
    && /home/$USERNAME/miniconda3/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main \
    && /home/$USERNAME/miniconda3/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r

# Create environment with Python 3.8 and conda dependencies
RUN conda create -n env_cad python=3.8 \
    cadquery=2.2.0 \
    numpy \
    matplotlib \
    scipy \
    pip \
    -c cadquery -c conda-forge -y

# Activate environment and install moab
RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    conda install -c conda-forge moab -y

# Install plasmaboundaries
RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    conda install -c conda-forge plasmaboundaries -y

# Install pip packages in correct order with specific versions
RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install multimethod==1.8

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install gmsh

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install brep_part_finder==0.4.1

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install brep_to_h5m==0.3.0

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install paramak==0.7.0

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install "jupyter-client<7"

RUN /home/$USERNAME/miniconda3/bin/conda run -n env_cad \
    pip install jupyter-cadquery==2.2.1

# Set up the working directory for the project
WORKDIR /home/$USERNAME/workspace

# Activate the environment by default when container starts
RUN echo "conda activate env_cad" >> /home/$USERNAME/.bashrc

# Set the default command to bash
CMD ["/bin/bash"]
