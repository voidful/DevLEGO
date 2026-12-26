#!/bin/bash

# Read versions
. /opt/legodev/versions.sh
# Load and validate the same settings as the offline planner.
. /opt/legodev/services.sh || exit 2

sudo chown -R "${USERNAME}:${USERNAME}" /user_data
# Persist user customizations across restarts.
for name in .bashrc .profile; do
    if [ ! -e "/user_data/$name" ]; then
        cp -n "/etc/skel/$name" /user_data/
    fi
done

sudo chown -R "${USERNAME}:${USERNAME}" /opt/legodev

# A new data volume has no virtual environment. Jupyter is also installed system-wide.
if [ -f /user_data/.venv/bin/activate ]; then
    source /user_data/.venv/bin/activate
    if ! grep -Fqx 'source /user_data/.venv/bin/activate' /user_data/.bashrc; then
        echo "source /user_data/.venv/bin/activate" >> /user_data/.bashrc
    fi
fi

if [ "$ENABLE_JUPYTER_LAB" = true ] || [ "$ENABLE_JUPYTER_NOTEBOOK" = true ]; then
    python -m ipykernel install --user --name=python-uv --display-name "Python (uv)"
fi

if [ "$ENABLE_CODE_SERVER" = "true" ]; then
    screen -S code-server -dm code-server --host 0.0.0.0 --config /opt/legodev/code-server/code-server.yaml
    sleep 2
fi

if [ "$ENABLE_JUPYTER_LAB" = "true" ]; then
    screen -S jupyter-lab -dm jupyter-lab --ip 0.0.0.0 --port "${JUPYTER_LAB_PORT}" --allow-root --NotebookApp.token="${PASSWORD}" --NotebookApp.password="${PASSWORD}"
    sleep 2
fi

if [ "$ENABLE_JUPYTER_NOTEBOOK" = "true" ]; then
    screen -S jupyter-notebook -dm jupyter-notebook --ip 0.0.0.0 --port "${JUPYTER_NOTEBOOK_PORT}" --allow-root --NotebookApp.token="${PASSWORD}" --NotebookApp.password="${PASSWORD}"
    sleep 2
fi

if [ "$ENABLE_TTYD" = "true" ]; then
    screen -S ttyd -dm /usr/bin/ttyd -p "${TTYD_PORT}" -c "${USERNAME}:${PASSWORD}" bash
fi

tail -f /dev/null
