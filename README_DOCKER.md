# Docker Setup for Magnetic Fusion OpenMC DAGMC Paramak Example

This Docker setup attempts to to run the fusion simulation environment using a Linux container and adding the legacy dependencies (broken) to the environment.

## Working Package Versions

This setup uses the following tested, working versions:
- **Python:** 3.8
- **paramak:** 0.7.0
- **cadquery:** 2.2.0
- **brep_part_finder:** 0.4.1
- **brep_to_h5m:** 0.3.0
- **multimethod:** 1.8
- **jupyter-cadquery:** 2.2.1
- **moab, plasmaboundaries:** latest from conda-forge

## Known Issues

* The HTML export function has compatibility issues with current library versions.

* The DAGMC geometry file (`dagmc.h5m`) will be created, though is also invalid as it does not render correctly in Paraview

## Prerequisites

1. **Install Docker Desktop for Mac**
   - Download from: https://www.docker.com/products/docker-desktop
   - Follow installation instructions
   - Make sure Docker Desktop is running (you'll see the Docker icon in your menu bar)

## Quick Start

### Option 1: Using Docker Compose (Recommended - Easier)

1. **Clone this respository**
   ```
   git clone https://github.com/dgreenfield0/inertial_fusion_openmc_dagmc_paramak_example.git
   ```

2. **Navigate to your project directory:**
   ```bash
   cd your/path/to/inertial_fusion_openmc_dagmc_paramak_example
   ```

3. **Check out the branch that has the Docker updates:**
   ```bash
   git checkout docker_linux_setup
   ```

4. **Build and start the container:**
   ```bash
   docker-compose up -d --build
   ```

5. **Enter the container:**
   ```bash
   docker-compose exec fusion-env bash
   ```

6. **You're now in the Linux environment! The conda environment is pre-activated.**
   ```bash
   # Verify you're in the right environment
   conda info --envs
   ```

7. **Run the DAGMC model example:**
   ```bash
   python 1_creation_of_dagmc_geometry.py
   ```
8. **Output from 1_creation_of_dagmc_geometry**
    * Note the error in the output for the HMTL document.
      ```
      AttributeError: 'OCP.Poly.Poly_Triangulation' object has no attribute 'Nodes'
      ```
   * The file `dagmc.h5m` has been created.

9. **Convert the h5m file to a vtk file to view in [Paraview](https://www.paraview.org/)**
   ```
   mbconvert dagmc.h5m dagmc.vtk
   paraview dagmc.vtk
   ```

10. **When you're done, exit the container:**
   ```bash
   exit
   ```

11. **Stop the container:**
   ```bash
   docker-compose down
   ```

## Usage Tips

### Accessing Generated Files

- Any files you create in `/home/fusion/workspace` inside the container will appear in your project directory on your Mac
- This is because the directory is mounted as a volume

### Modifying the Environment

If you need to install additional packages:

```bash
# Inside the container
conda install -c conda-forge package-name

# Or with pip
pip install package-name
```

To make changes permanent, update `environment_cad.yml` and 

rebuild:
```bash
docker-compose down
docker-compose up -d --build
```
## Troubleshooting

### Starting fresh
```bash
# Remove everything and start over
docker-compose down -v
docker-compose up -d --build
```
