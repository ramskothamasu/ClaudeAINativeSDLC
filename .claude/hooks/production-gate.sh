#!/bin/bash
# Production deploys require a named release authorization
shopt -s nocasematch
if ! cmd=$(jq -er '.tool_input.command'); then
   echo "The release gate couldn't read the command. Is jq installed?" >&2
   exit 2
fi
if [[ "$cmd" == *"deploy"* && "$cmd" == *"production"* ]]; then
   if [ -z "$RELEASE_APPROVAL" ]; then
     echo "Production deploys need a release authorization." >&2
     exit 2 # exit 2 blocks the action; the message goes to Claude
   fi
fi
exit 0
