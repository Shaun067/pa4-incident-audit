## Fault 1: down devices are not sorted
Symptom: AssertionError 'sw-edge-07' != 'sw-acc-03'
Cause: AssertionError: assert ['sw-edge-07', 'sw-acc-03'] == ['sw-acc-03', 'sw-edge-07'], the order was incorrect 
Fix: I used the sorted() function to reorder it
Prevent: A way to prevent this would be to test each function before hand

## Fault 2: uptime percentage is wrong
Symptom: AssertionError , 133.3 != 75 and 200 != 50
Cause: uptime percent is more than a 100 as the arguments are placed in the wrong order in uptime_percent() function 
Fix: swap that uptime_percent() function arguments called in summary() function
Prevent: An if statement to check that uptime_percent never exceeds 100% would help identify the error sooner 

## Fault 3: CI test job has no checkout step
Symptom: reading ci.yml, the test job installs Python and pytest and runs pytest -q, but it has no "Get the code" step like the package job has. On GitHub, pytest would run in an empty folder and find no tests
Cause: a GitHub Actions runner starts empty, the repository files only get onto it when actions/checkout runs
Fix: in .github/workflows/ci.yml, I added a first step "Get the code" using actions/checkout@v5 to the test job
Prevent: start every job from a template that begins with a checkout step, and only merge when the CI run is green

## Fault 4: Dockerfile uses ARG SEED after the LABEL that needs it
Symptom: reading the Dockerfile, LABEL org.bytown.seed=$SEED comes before ARG SEED=11, so the label in the built image would be empty even with --build-arg SEED=11
Cause: a build argument only exists from the line where ARG declares it, so on the earlier LABEL line $SEED was empty
Fix: in Dockerfile, I moved ARG SEED=11 above the LABEL org.bytown.seed=$SEED line
Prevent: put all ARG lines right after FROM, and check the built image with docker inspect in CI to confirm the label has the right value

## Fault 5: Jenkinsfile hides failing tests with || true
Symptom: reading the Jenkinsfile, the Test stage runs .venv/bin/python -m pytest -q || true, so the build stays green even when tests fail (like the 3 failing tests at the start)
Cause: || true makes the command always exit with 0, so Jenkins never sees the failure code from pytest
Fix: in Jenkinsfile, I removed || true from the pytest line in the Test stage
Prevent: review pipeline changes for || true, and require a green build before merging so it can really fail

## Fault 6: compose.yaml ports is a string instead of a list
Symptom: reading compose.yaml, ports: "8811:8811" is one string while environment above it is a list, docker compose up would reject the file and the service would not start
Cause: in a compose file ports must be a list of port mappings, a single string is the wrong type
Fix: in compose.yaml, I changed it to ports: followed by - "8811:8811" on the next line
Prevent: run docker compose config in CI every time compose.yaml changes, because it validates the file

## Fault 7: Ansible "creates" checks the wrong file
Symptom: reading ansible/site.yml, the task "Start linkwatch if it is not running" has creates: /tmp/linkwatch.out, but the command writes linkwatch.out inside app_dir, so every playbook run would start another server
Cause: creates only skips the task if that exact file exists, and the command never creates /tmp/linkwatch.out, so the check is always false and a second server cannot use port 8811
Fix: in ansible/site.yml, I changed it to creates: "{{ app_dir }}/linkwatch.out"
Prevent: run the playbook twice in CI and expect changed=0 the second time

## Fault 8: restart handler pkill kills its own shell
Symptom: reading ansible/site.yml, the handler "Restart linkwatch" runs pkill -f server.py; nohup python3 server.py ..., so the old server would be stopped but the new one might never start
Cause: pkill -f matches the full command line of every process, and the shell running the handler has server.py in its own command line, so pkill can kill that shell before nohup runs
Fix: in ansible/site.yml, I changed the pattern to pkill -f "[s]erver.py", which still matches the real python3 server.py process but not the shell
Prevent: run the app as a service (systemd) with a proper restart instead of killing processes by name
