## 2026-12-23

# тесты на CI падают -

тесты на CI падают -
```
FFFFF.FF

Failures:

  1) declarative reconciliation reuses nodes, ignores immutable call arguments and applies setters
     Failure/Error: NONOGL.get_x(panel1.handle).should eq(7) # changed constructor arg is ignored

       Expected: 7
            got: 0

Error:      # spec\reactive_spec.cr:62

  2) declarative reconciliation keeps Edit text that is not reassigned by a setter
     Failure/Error: native_text(edit).should eq("initial")

       Expected: "initial"
            got: ""

Error:      # spec\reactive_spec.cr:81

  3) declarative reconciliation reorders keyed children without recreating them
     Failure/Error: seen["x"].handle.should_not eq(0)

       Expected: actual_value != 0
            got: 0

Error:      # spec\reactive_spec.cr:127

  4) declarative reconciliation destroys a removed middle subtree and keeps its siblings
     Failure/Error: GUI::BY_HANDLE.has_key?(old_handle).should be_false

       Expected: false
            got: true

Error:      # spec\reactive_spec.cr:166

  5) declarative reconciliation replaces only a mismatched unkeyed slot
     Failure/Error: GUI::BY_HANDLE.has_key?(old_first_handle).should be_false

       Expected: false
            got: true

Error:      # spec\reactive_spec.cr:202

  6) declarative reconciliation flushes property setters once per frame and coalesces invalidates
     Failure/Error: NONOGL.get_x(label.handle).should eq(42)

       Expected: 42
            got: 0

Error:      # spec\reactive_spec.cr:247

  7) panel scrolling measures content, clamps offsets and disables axes
     Failure/Error: host.scroll_max_x.should eq(300)

       Expected: 300
            got: 0

Error:      # spec\scroll_spec.cr:27

Finished in 230.93 milliseconds
8 examples, 7 failures, 0 errors, 0 pending

Failed examples:

crystal spec spec\reactive_spec.cr:32 # declarative reconciliation reuses nodes, ignores immutable call arguments and applies setters
crystal spec spec\reactive_spec.cr:68 # declarative reconciliation keeps Edit text that is not reassigned by a setter
crystal spec spec\reactive_spec.cr:98 # declarative reconciliation reorders keyed children without recreating them
crystal spec spec\reactive_spec.cr:134 # declarative reconciliation destroys a removed middle subtree and keeps its siblings
crystal spec spec\reactive_spec.cr:178 # declarative reconciliation replaces only a mismatched unkeyed slot
crystal spec spec\reactive_spec.cr:233 # declarative reconciliation flushes property setters once per frame and coalesces invalidates
crystal spec spec\scroll_spec.cr:18 # panel scrolling measures content, clamps offsets and disables axes
Exception: D:\a\iugl\iugl\tools\test-crystal.ps1:16
Line |
  16 |  … $LASTEXITCODE -ne 0) { throw "Crystal specs failed ($LASTEXITCODE)" }
     |                           ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     | Crystal specs failed (1)
Error: Process completed with exit code 1.
```
https://github.com/konovod/iugl/actions/runs/51303465751/job/158484127422
