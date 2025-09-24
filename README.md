# ToDo App Infrastructure Overview

This project provisions a complete Azure infrastructure for a modern ToDo application, including a React web frontend, C# API backend, Azure SQL Database, monitoring, and secure secret management. All resources are defined as code using Terraform for repeatable, auditable deployments.

## Infrastructure Architecture Diagram

The following diagram illustrates the main Azure resources and their relationships as provisioned by the Terraform code in the `infra` folder:

![Infrastructure architecture diagram](assets/todo-infra.jpg)
<sup>Infrastructure-level architecture (see `infra/` for source)</sup>

### Key Components

- **Resource Group**: All resources are deployed into a single Azure resource group for easy management.
- **AKS (Azure Kubernetes Service)**: Hosts the API and web application containers, providing scalable orchestration.
- **Azure Container Registry (ACR)**: Stores Docker images for both the API and web apps. AKS is granted pull permissions.
- **Azure Key Vault**: Securely stores secrets such as SQL admin credentials and connection strings. AKS is granted access to retrieve secrets.
- **Azure SQL Database**: Stores application data. Credentials are managed via Key Vault.
- **Application Insights**: Provides monitoring and telemetry for the application, with connection details stored in Key Vault.
- **External Secrets Operator (Helm)**: Syncs secrets from Azure Key Vault into Kubernetes for use by workloads.

### How it Works

1. **Container images** for the API and web app are built and pushed to ACR.
2. **AKS** pulls these images and runs the workloads.
3. **Secrets** (such as database credentials) are managed in Azure Key Vault and synced to AKS using the External Secrets Operator.
4. **Application Insights** collects logs and metrics from the running applications for monitoring and troubleshooting.

This setup ensures secure, scalable, and observable cloud-native deployments using best practices for identity, secret management, and monitoring.


# Next Steps: Apply Terraform

To provision the infrastructure described above, follow these steps:

1. Open a terminal, login to azure and navigate to the `infra` directory:
	```sh
    az login
	cd infra
	```
2. Initialize Terraform (only needed once per environment):
	```sh
	terraform init
	```
3. Review the planned changes:
	```sh
	terraform plan
	```
4. Apply the configuration to create resources in Azure:
	```sh
	terraform apply
	```
	Confirm the action when prompted.

After Terraform completes, your Azure infrastructure will be ready for application deployment.

# Next Steps: Deploy to Kubernetes

After provisioning your Azure infrastructure, follow these steps to build and deploy your application and supporting services to your AKS cluster:

1. **Deploy Grafana (for monitoring):**
	```sh
	kubectl apply -f k8s/grafana.yaml
    URL: http://51.105.131.201:3000/
    Username: admin
	```

2. **Deploy External Secrets Operator related manifest:**
	```sh
	kubectl apply -f k8s/external-secrets.yaml
	```

3. **Deploy MSSQL manifest:**
	```sh
	kubectl apply -f k8s/mssql.yaml

4. **Build and push the API Docker image:**
	```sh
    az login
    az acr login --name bdodevopstodoapi
	cd src/api
	docker build -t bdodevopstodoapi.azurecr.io/todo-api:latest .
	docker push bdodevopstodoapi.azurecr.io/todo-api:latest
	cd ../..
	```

5. **Deploy the API to AKS:**
	```sh
	kubectl apply -f k8s/api.yaml
    ```

6. **Build and push the Web Docker image:**
	```sh
	cd src/web
    az acr login --name bdodevopstodoweb
    docker build --build-arg VITE_API_BASE_URL=http://api.bdodevops.com -t bdodevopstodoweb.azurecr.io/todo-web:latest .
	docker push bdodevopstodoweb.azurecr.io/todo-web:latest
	cd ../..
	```

7. **Deploy the Web frontend to AKS:**
	```sh
	kubectl apply -k k8s/web.yaml
	```

# Expose grafana, api and web app using nginx-ingress


```sh
kubectl apply -f k8s/ingress.yaml
```
add following line in the host file
```sh
nginx-ingress-ip web.bdodevops.com
nginx-ingress-ip api.bdodevops.com
nginx-ingress-ip grafana.bdodevops.com
```
now access the api using following url
```sh
API: http://api.bdodevops.com
Grafana: http://grafana.bdodevops.com
Web: http://web.bdodevops.com
```

1. **Output: API http://api.bdodevops.com**

    - ![API Service Output](assets/api.png)
        <sup>Output of `http://api.bdodevops.com`</sup>

2. **Output: API http://grafana.bdodevops.com**

    - ![API Service Output](assets/grafana.png)
        <sup>Output of `http://grafana.bdodevops.com`</sup>

3. **Output: API http://web.bdodevops.com**

    - ![API Service Output](assets/web.png)
        <sup>Output of `http://web.bdodevops.com`</sup>


# Monitoring and Alerts Dashboards

The following assets provide visual insights into the health and monitoring of your Kubernetes workloads:

## Pods Dashboard

![Pods Dashboard](assets/Pods-Dashboard.png)
<sup>This dashboard displays CPU usage, pod availability, and memory usage for all pods. You can filter the metrics by namespace to focus on specific workloads or environments.</sup>

## Alerts Overview

![Alerts Overview](assets/alert.png)
<sup>This view shows active and historical alerts configured for your cluster, helping you quickly identify issues and trends.</sup>

## Alert Notification Example

![Alert Sending Email](assets/alert-sending-email.png)
<sup>Example of an automated email notification sent when an alert is triggered, ensuring prompt awareness and response to critical events.</sup>

### Example Alert Notification Logs

```
logger=ngalert.notifier t=2025-09-04T08:50:50.055360047Z level=error component=alertmanager orgID=1 component=dispatcher pipeline_time=2025-09-04T08:50:50.054401148Z aggrGroup="{}/{__grafana_autogenerated__=\"true\"}/{__grafana_receiver__=\"grafana-default-email\"}:{alertname=\"%Memory Used\", grafana_folder=\"Kubernetes Alerts\"}" alerts="[%Memory Used[b01c0f[][active]]" msg="Notify for alerts failed" num_alerts=1 err="grafana-default-email/email[0]: notify retry canceled due to unrecoverable error after 1 attempts: SMTP not configured, check your grafana.ini config file's [smtp] section"
logger=cleanup t=2025-09-04T08:52:21.230059121Z level=info msg="Completed cleanup jobs" duration=91.633482ms
logger=plugins.update.checker t=2025-09-04T08:52:21.31278962Z level=info msg="Update check succeeded" duration=33.192581ms
```

**Explanation:**

The logs above show that the alert notification failed to send via email. The key error is:

`SMTP not configured, check your grafana.ini config file's [smtp] section`

This means that Grafana's SMTP settings are not configured, so it cannot send email notifications for alerts. To resolve this, update the `[smtp]` section in your `grafana.ini` configuration file with valid SMTP server details and restart Grafana. Once configured, alert emails will be sent successfully when triggered.