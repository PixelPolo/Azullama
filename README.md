# Azullama

Azullama is a chatbot application deployed on Azure.  
The stack contains:

- **Frontend**: A simple HTML, CSS, and JavaScript app running in a container app.
- **Backend**: An Express.js server running in a container app, exposing endpoints for chat.
- **Database**: Azure Cosmos DB for storing conversations and messages.

## Screenshot

<img src="screenshot.png" alt="Screenshot of the application" width="400">

## Technologies Used

The backend container contains an Ollama server running a small LLM model.  
For more information, please refer to the [Ollama website](https://ollama.com/).

## Deployment

The application is deployed using Terraform.
The following requirements must be met to deploy the application:

- An Azure account with permissions to create resources.
- Terraform installed locally.
- Azure CLI installed and authenticated.

To deploy the application, run the following commands:

```bash
chmod +x ./main/main.sh && ./main/main.sh
```

## Destroying the infrastructure

To destroy the infrastructure, run the following command:

```bash
chmod +x ./main/destroy.sh && ./main/destroy.sh
```

## Azure infrastructure

The Terraform code creates the following resources:

- Resource Group
- Azure Container Apps Environment
- Azure Container Registry for storing container images
- Azure Container App for the backend
- Azure Container App for the frontend
- Azure Cosmos DB database account
- Azure Cosmos DB SQL database
- Azure Cosmos DB SQL container

## Notes

This PoC is meant for demonstration purposes only and is not production-ready.  
This repository was created to improve my knowledge of Azure and Terraform basics.