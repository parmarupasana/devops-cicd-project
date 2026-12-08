# Automated CI/CD Pipeline Using Jenkins and Docker

## 1. Project Overview

This project demonstrates an automated Continuous Integration and Continuous Deployment (CI/CD) pipeline using Jenkins, GitHub, Docker, and Docker Hub.

Whenever changes are pushed to the GitHub repository, Jenkins automatically checks out the latest source code, builds a Docker image, pushes it to Docker Hub, and deploys the application to an Ubuntu virtual machine.

The deployment process also includes an automated health check and a rollback mechanism to restore the previous working version if a new deployment fails.

## 2. Project Objectives

- Automate application build and deployment.
- Integrate GitHub with Jenkins.
- Containerize the application using Docker.
- Store Docker images in Docker Hub.
- Deploy the application remotely to an Ubuntu VM.
- Perform automated application health checks.
- Implement and test automatic rollback.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Git and GitHub | Source code management |
| Jenkins | CI/CD automation |
| Docker | Application containerization |
| Docker Hub | Docker image registry |
| Ubuntu | Deployment environment |
| VMware | Virtual machine platform |
| SSH | Secure remote deployment |
| Nginx | Web server |
| Bash | Deployment and rollback scripting |

## 4. Project Architecture

The pipeline follows this workflow:

```text
Developer
    |
    v
GitHub Repository
    |
    v
Jenkins (Windows)
    |
    v
Docker Image Build
    |
    v
Docker Hub
    |
    v
SSH Connection
    |
    v
Ubuntu VM (VMware)
    |
    v
Pull Docker Image
    |
    v
Deploy Container
    |
    v
Application Health Check
    |
    +----------------------+
    |                      |
    v                      v
Health Check Pass     Health Check Fail
    |                      |
    v                      v
Deployment Success    Automatic Rollback
                           |
                           v
                    Previous Working Image
```

## 5. Project Structure

```text
devops-cicd-project/
│
├── app/
│   └── index.html
│
├── Dockerfile
├── deploy.sh
└── README.md
```

### Dockerfile

The Dockerfile uses the lightweight Nginx Alpine image and copies the application files into the Nginx web directory.

```dockerfile
FROM nginx:alpine
COPY app/ /usr/share/nginx/html/
EXPOSE 80
```

### deploy.sh

The deployment script performs the following operations:

1. Identifies the currently deployed Docker image.
2. Pulls the new Docker image.
3. Removes the previous container.
4. Starts a new container.
5. Checks application health using curl.
6. Restores the previous image if deployment fails.
7. Verifies that the restored application is healthy.

## 6. CI/CD Pipeline Workflow

### Step 1: Source Code Management

The application source code is maintained in GitHub.

Jenkins retrieves the latest code from the main branch using Git integration and Poll SCM.

### Step 2: Jenkins Build

Jenkins automatically starts a build when it detects repository changes.

### Step 3: Docker Image Creation

Jenkins builds a Docker image using the Dockerfile.

Each build receives a unique version tag based on the Jenkins build number.

### Step 4: Docker Hub Integration

Jenkins authenticates with Docker Hub using stored Jenkins credentials.

The newly created Docker image is tagged and pushed to:

`upasanaparmar/devops-cicd-project`

### Step 5: Remote Deployment

Jenkins connects to the Ubuntu virtual machine using SSH key authentication.

It transfers and executes the deployment script on the remote machine.

The application runs inside a Docker container and is exposed through port 8081.

### Step 6: Health Check

The deployment script uses curl to verify whether the application responds successfully.

If the application responds, deployment is marked successful.

### Step 7: Automatic Rollback

If the new deployment fails its health check, the script removes the failed container and attempts to restore the previously deployed Docker image.

The restored application is checked again to confirm recovery.

## 7. Deployment Environment

| Component | Configuration |
|---|---|
| Jenkins | Windows machine |
| Deployment server | Ubuntu VMware VM |
| Deployment port | 8081 |
| Container port | 80 |
| Web server | Nginx |
| Docker image repository | upasanaparmar/devops-cicd-project |

Application URL:

`http://192.168.25.128:8081`

## 8. Testing and Verification

The following operations were successfully verified:

- Jenkins automatically retrieves source code from GitHub.
- Docker images are built and pushed to Docker Hub.
- Jenkins connects to the Ubuntu VM using SSH.
- New application versions are deployed remotely.
- Application health checks return HTTP 200 OK.
- A controlled deployment failure was tested.
- The rollback script successfully restored Docker image version 22.
- The restored application was verified as running.

## 9. Key DevOps Concepts Learned

Through this project, I gained practical experience with:

- Continuous Integration and Continuous Deployment.
- Jenkins automation and build pipelines.
- Docker image building, tagging, and pushing.
- Docker Hub integration.
- SSH-based remote deployment.
- Linux deployment scripting.
- Application health checks.
- Automated rollback and deployment recovery.
- Version-based Docker image management.

## 10. Future Improvements

- Implement blue-green deployment.
- Integrate Prometheus and Grafana monitoring.
- Add automated testing before deployment.
- Extend deployment to a cloud environment.
- Explore Kubernetes-based deployment.

## 11. Conclusion

This project demonstrates an end-to-end automated CI/CD pipeline using Jenkins, GitHub, Docker, and Ubuntu.

It reduces manual deployment work and improves deployment reliability through automated health checks and rollback functionality.

The project provided practical experience in CI/CD automation, containerization, remote deployment, and basic deployment recovery strategies.