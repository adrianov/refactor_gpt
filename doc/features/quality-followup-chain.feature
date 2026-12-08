Feature: Quality stop-hook follow-up chain stays armed across transcript lag
  The Cursor/omp stop pipeline must not re-emit the same VERIFY (or scatter /
  schema) advisory when chain detection flaps. A written pending follow-up is
  enough to stay mid-cycle even when loop_count is missing or the injected
  user turn is not yet in the transcript.

  Scenario: Pending follow-up keeps the chain without loop_count
    Given the stop hook previously emitted VERIFY and wrote a pending file
    And the stop payload has no loop_count
    And the transcript does not yet contain the injected VERIFY text
    When the stop pipeline boots
    Then follow-up chain detection is true
    And review flags from the prior emission are left set

  Scenario: Fresh turn without pending does not clear armed review flags alone
    Given VERIFY was already emitted earlier in the session
    And there is no pending follow-up file
    And chain detection is false
    When the stop pipeline boots
    Then the VERIFY review flag remains set so review does not re-emit VERIFY

  Scenario: Stalled identical follow-up keeps review flags
    Given the same VERIFY follow-up has repeated enough to trip the stall breaker
    When the stall path runs
    Then stage and pending markers are cleared
    But VERIFY, scatter, and schema review flags remain so the next stop can fall through

  Scenario: No-op commit with leftover dirt keeps review flags
    Given VERIFY and scatter were already emitted and their review flags are set
    And the working tree still has uncommitted module edits
    When the commit stage returns nothing because dirt matches the prior marker
    Then stage and pending markers are cleared
    But VERIFY and scatter review flags remain
    And the next stop does not re-emit the VERIFY or scatter advisory
