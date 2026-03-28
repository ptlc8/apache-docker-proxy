#!/bin/sh
set -e

# Force Docker API version to 1.43
export DOCKER_API_VERSION=1.43

# Wait for docker socket to be available
while [ ! -S /tmp/docker.sock ]; do
    echo "Waiting for docker socket..."
    sleep 1
done

echo "Docker socket is ready"

# Function to connect http-daemon to networks
connect_networks() {
    # Find the http-daemon container ID
    HTTP_DAEMON_ID=$(docker -H unix:///tmp/docker.sock ps --filter "label=com.docker.compose.service=http-daemon" --filter "label=com.docker.compose.project=apache-docker-proxy" -q | head -n1)
    
    if [ -z "$HTTP_DAEMON_ID" ]; then
        echo "Warning: http-daemon container not found yet"
        return
    fi
    
    echo "Found http-daemon container: $HTTP_DAEMON_ID"
    
    # Get all containers with webproxy labels (path, subdomain, port, etc.)
    WEBPROXY_CONTAINERS=$(docker -H unix:///tmp/docker.sock ps -q --filter "label=webproxy.subdomain")
    WEBPROXY_PATH_CONTAINERS=$(docker -H unix:///tmp/docker.sock ps -q --filter "label=webproxy.path")
    WEBPROXY_CONTAINERS=$(echo "$WEBPROXY_CONTAINERS $WEBPROXY_PATH_CONTAINERS" | tr ' ' '\n' | sort -u | tr '\n' ' ')
    
    if [ -z "$WEBPROXY_CONTAINERS" ]; then
        echo "No containers with webproxy labels found"
        return
    fi
    
    # Extract unique networks from these containers
    NETWORKS=$(docker -H unix:///tmp/docker.sock inspect $WEBPROXY_CONTAINERS --format '{{range $net,$v := .NetworkSettings.Networks}}{{$net}}{{"\n"}}{{end}}' | sort -u)
    
    # Connect http-daemon to each network if not already connected
    for network in $NETWORKS; do
        # Skip if already connected
        if docker -H unix:///tmp/docker.sock inspect $HTTP_DAEMON_ID --format "{{range \$net,\$v := .NetworkSettings.Networks}}{{if eq \$net \"$network\"}}connected{{end}}{{end}}" | grep -q "connected"; then
            echo "Already connected to network: $network"
        else
            echo "Connecting http-daemon to network: $network"
            docker -H unix:///tmp/docker.sock network connect "$network" "$HTTP_DAEMON_ID" 2>&1 || echo "Failed to connect to $network (might be already connected or network doesn't exist)"
        fi
    done
}

# Start docker-gen first
docker-gen "$@" &
DOCKER_GEN_PID=$!

# Wait for http-daemon and connect networks in background
{
    sleep 2
    for i in $(seq 1 30); do
        HTTP_DAEMON_ID=$(docker -H unix:///tmp/docker.sock ps --filter "label=com.docker.compose.service=http-daemon" --filter "label=com.docker.compose.project=apache-docker-proxy" -q | head -n1)
        if [ -n "$HTTP_DAEMON_ID" ]; then
            echo "http-daemon found on attempt $i, connecting networks..."
            connect_networks
            break
        fi
        echo "Waiting for http-daemon... (attempt $i/30)"
        sleep 1
    done
} &

# Monitor docker events and reconnect networks when needed
docker -H unix:///tmp/docker.sock events --filter 'event=start' --filter 'label=webproxy.path' --format '{{.Actor.Attributes.name}}' | while read container; do
    echo "New container started with webproxy label: $container"
    connect_networks
done &

# Wait for docker-gen to exit
wait $DOCKER_GEN_PID
