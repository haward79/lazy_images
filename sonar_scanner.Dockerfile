
FROM sonarsource/sonar-scanner-cli:12.5.0.4351_8.5.0

USER root

ENV SCRIPT_PATH=/usr/local/bin/entry.bash

RUN cat > $SCRIPT_PATH <<'EOF'
#!/bin/bash

if [[ "$GIT_DEPTH" -ne 0 ]] || [[ "$GIT_STRATEGY" != 'clone' ]]
then
  echo 'Please set env var $GIT_DEPTH to 0 and $GIT_STRATEGY to clone in your CI job'
  exit 1
fi

git config --global --add safe.directory "$CI_PROJECT_DIR"

export SONAR_USER_HOME="${CI_PROJECT_DIR}/.sonar"
export SONAR_PROJECT_VERSION="${CI_COMMIT_SHORT_SHA}"

sonar-scanner \
  -Dsonar.host.url="${SONAR_HOST_URL}" \
  -Dsonar.projectKey="${SONAR_PROJECT_KEY}" \
  -Dsonar.projectVersion="${SONAR_PROJECT_VERSION}" \
  -Dsonar.python.version="${SONAR_PYTHON_VERSION:-3.12}" \
  -Dsonar.qualitygate.wait=true \
  "$@"
EOF

RUN chown scanner-cli: $SCRIPT_PATH
RUN chmod 555 $SCRIPT_PATH

USER scanner-cli

ENTRYPOINT [""]
