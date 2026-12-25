Describe 'unit tests'
  It 'reports init error for missing handler script'
    When run ./scripts/test-unit.sh missing-handler-file
    The status should be success
  End

  It 'reports init error for missing handler function'
    When run ./scripts/test-unit.sh missing-handler-function
    The status should be success
  End

  It 'reports init error for unreadable handler file'
    When run ./scripts/test-unit.sh unreadable-handler
    The status should be success
  End

  It 'reports invocation error for non-zero exit'
    When run ./scripts/test-unit.sh handler-exit
    The status should be success
  End

  It 'reports invocation error with stderr stackTrace'
    When run ./scripts/test-unit.sh handler-exit-stderr
    The status should be success
  End

  It 'escapes error payloads with control characters'
    When run ./scripts/test-unit.sh handler-exit-escape
    The status should be success
  End

  It 'exits when response POST fails'
    When run ./scripts/test-unit.sh response-post-failure
    The status should be success
  End

  It 'exits when error POST fails'
    When run ./scripts/test-unit.sh error-post-failure
    The status should be success
  End

  It 'handles large payloads'
    When run ./scripts/test-unit.sh large-payload
    The status should be success
  End

  It 'cleans invocation env vars between invocations'
    When run ./scripts/test-unit.sh env-var-cleanup
    The status should be success
  End

  It 'propagates _X_AMZN_TRACE_ID per invocation'
    When run ./scripts/test-unit.sh xray-trace-env
    The status should be success
  End

  It 'logs X-Ray segment when sampled'
    When run ./scripts/test-unit.sh xray-segment-log
    The status should be success
  End

  It 'skips X-Ray segment log when unsampled'
    When run ./scripts/test-unit.sh xray-segment-unsampled
    The status should be success
  End

  It 'skips X-Ray segment log without daemon address'
    When run ./scripts/test-unit.sh xray-segment-log-disabled
    The status should be success
  End
End

Describe 'response streaming'
  It 'streams response when response mode is streaming'
    When run ./scripts/test-unit.sh streaming-response
    The status should be success
  End
End

Describe 'release version check'
  Mock git
    exit 1
  End

  Mock curl
    case "$2" in
      https://raw.githubusercontent.com/aws/aws-cli/v2/CHANGELOG.rst)
        printf '%s\n' 'CHANGELOG' '2.45.0-credsd-preview' '2.44.8' '2.44.7'
        ;;
      https://awscli.amazonaws.com/awscli-exe-linux-aarch64-2.44.8.zip|\
      https://awscli.amazonaws.com/awscli-exe-linux-x86_64-2.44.8.zip)
        exit 0
        ;;
      *) exit 1 ;;
    esac
  End

  It 'selects the latest stable AWS CLI v2 version'
    export RELEASE_VERSION= AWSCLI_VERSION= GITHUB_OUTPUT=
    When run script ./scripts/check_release.sh
    The status should be success
    The output should equal 'Release version 2.44.8 does not exist; proceeding.'
  End
End
