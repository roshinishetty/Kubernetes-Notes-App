# Kubernetes-Notes-App
I'm creating a 3-tier notes app on Kubernetes minikube nodes that allows taking notes, persists them and allows search by title. Also, there is a backup job on the database that runs every few mins and creates snapshot files.

## Setup

1. Clone the repository `git clone https://github.com/roshinishetty/Kubernetes-Notes-App.git`
`cd Kubernetes-Notes-App`
2. Open Docker Desktop; Create and load images locally
`docker build -t flask-notes:v1.0 ./flask-notes`
`minikube image load flask-notes:v1.0`
`docker build -t notes-nginx:1.0 ./frontend-notes`
`minikube image load notes-nginx:1.0 `
3. Create Kubernetes components:
i. Create namespace - `kubectl create namespace notes`
`kubectl config set-context --current --namespace=notes`
ii. Deploy database tier - `kubectl create -f postgres/postgres-stateful.yaml -f postgres/postgres-service.yaml -f postgres/postgres-headless.yaml`
iii. Deploy application tier - `kubectl create -f api/api-deploy.yaml -f api/api-service.yaml`
iv. Deploy frontend tier - `kubectl create -f frontend/frontend-deploy.yaml -f frontend/frontend-service.yaml`
v. Deploy the CronJob - `kubectl create -f CronJob/backup-pvc.yaml -f CronJob/db_backup.yaml; kubectl create job --from=cronjob/db-backup backup-now;`
4. Verify all the components are running and port forward the frontend service endpoint - `kubectl get pods,svc,deploy,statefulset,jobs;kubectl port-forward svc/frontend 8080:80`
5. Find the app running at - http://localhost:8080/notes.


## Architecture

### Kubernetes Components

The bottom most tier is the PostgreSQL database that stores all the notes. This is a scablable single pod Stateful set, for the database needs state persistence and stable network identities. There are 2 services associated with this tier - a standard service that gives a single virtual IP and DNS name for load-balancing across pods. And a headless service for addressing it from outside this tier with stable network identities and is replication safe. 

The second tier is the application layer, that projects all the REST APIs for creating notes, search, delete and health check of the pods, along with the HTML. The Deployment creates multiple pods as replication is safe in the stateless application, where state is stored in the database tier.

The frontend tier exposes the static html page thorugh its port, and this deployment creates 2 pods.

## Verification Tests:
1. `kubectl get pods` shows 2 frontend, 2 API, and 1 postgres-0 pod, all Running.
2. You can add and list notes in the browser.
3. Persistence test: By deleting the single postgres pod, postgres-stateful-0, the app still runs and shows all the notes created earlier. The data still persists in the volume and is safely mounted to the new postgres pod.
4. Self healing test: Deleting the API pods, either 1, 2 or all 3 of them creates new pods immediately and the app keeps running. The downtime when all are deleted at once seems negligible here. 
5. Rollout test: Changing the API image tag to a broken version, and then `rollout undo` to a specific older revision brings the app back in working condition.
6. Scaling test: Scaling to N replicas of each tier, I see N endpoints for the service listed.
7. Service Discovery Test: API service is discoverable from other pods created within this namespace.


Some debugging tips I learnt:
1. If a service is not accessible by the next service calling it, check if its a DNS issue. If not, check if the IP and port are configured correctly. 
2. For StatefulSets, dont apply changes, rather replace them with new config files.
