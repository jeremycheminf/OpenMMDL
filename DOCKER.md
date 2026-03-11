# Running OpenMMDL with Docker Compose

This guide covers the recommended way to run OpenMMDL on Windows and macOS using Docker Compose.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- NVIDIA GPU with drivers installed (optional, but recommended for performance)
- This repository cloned locally

## Setup

Clone the repository and navigate into it:

```bash
git clone https://github.com/wolberlab/OpenMMDL
cd OpenMMDL
```

Build the Docker image:

```bash
docker compose build
```

This will take several minutes on first run as it downloads and installs all dependencies.

## Starting the Container

```bash
docker compose up -d
```

This starts the container in the background. The OpenMMDL Setup web interface is now available at:

```
http://localhost:5000
```

## Workflow

### 1. Setup — Prepare your simulation

Open [http://localhost:5000](http://localhost:5000) in your browser. Use the web interface to:

- Upload your protein PDB and ligand SDF files
- Configure simulation parameters (force field, water model, duration, etc.)
- Enable OpenMMDL Analysis if desired
- Download the generated simulation script

### 2. Simulation — Run MD

Place your input files in the repository folder (it is mounted as `/app` inside the container). Then run the simulation:

```bash
docker exec -it openmmdl_container bash
cd /app
openmmdl simulation -f output -t protein.pdb -s OpenMMDL_Simulation.py -l ligand.sdf
```

Simulation output is written to the `output/` folder in your repository directory.

### 3. Analysis — Analyze the trajectory

After the simulation completes, run the analysis from inside the container:

```bash
docker exec -it openmmdl_container bash
cd /app/output/Final_Output/All_Atoms
openmmdl analysis \
    -t centered_top.pdb \
    -d centered_traj.dcd \
    -l ligand.sdf \
    -n LIG \
    -b 40 -m 1 \
    -r Yes -p True -w True --watereps 1.0
```

For RNA/nucleic acid receptors add `-nuc True`:

```bash
openmmdl analysis -t centered_top.pdb -d centered_traj.dcd -l ligand.sdf -n LIG -b 40 -m 1 -r Yes -p True -w True --watereps 1.0 -nuc True
```

Analysis outputs (binding mode figures, RMSD plots, barcodes, pharmacophores, stable water clusters) are written into the same directory.

### 4. Visualization — View results in Jupyter

From inside the container, navigate to your analysis output directory and launch the visualization notebook:

```bash
docker exec -it openmmdl_container bash
cd /app/output/Final_Output/All_Atoms
openmmdl visualization --port 8890
```

The terminal will print a URL like:

```
http://127.0.0.1:8890/tree?token=abc123...
```

Open that URL in your browser. The `visualization.ipynb` notebook will be present in the file browser — open it and run the cells to view the 3D trajectory with NGLview interaction clouds.

> **Note:** Ports 8888–8892 are mapped by the container. If port 8890 is already in use, try `--port 8889` or `--port 8891`.

## Stopping the Container

```bash
docker compose down
```

## GPU Support

The `docker-compose.yml` is configured to use all available NVIDIA GPUs automatically. Ensure the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html) is installed on your host system. If no GPU is available, OpenMM will fall back to CPU.

## Rebuilding After Code Changes

If you modify any source files, rebuild the image to apply changes:

```bash
docker compose build && docker compose down && docker compose up -d
```
