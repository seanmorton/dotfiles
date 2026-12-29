# At the time of writing no documented config file exists..
# https://docs.docker.com/sandboxes-cli/configuration/settings
set -e
sbx settings set browser.enabled false
sbx settings set clipboard.textCopy true
sbx settings set sandbox.fuse false
sbx settings set ssh.agentForwardingEnabled false
sbx settings set telemetry.disabled true

sbx daemon restart
