# Phase 2 — Block 16: accessibility, performance and compatibility

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 1, 10, 11, 12, 13, 14 and 15.  
**Scope:** platform matrix, accessibility requirements, performance budgets, repeatable test runs, compatibility results and quality issues.

## 1. Objective

Define how the reconstructed game will be measured and tested across supported browsers, operating systems, screen sizes and input methods.

This block deliberately separates:
- **Historical observations:** behavior or limits demonstrated by a preserved build or reliable source.
- **Reconstruction targets:** requirements chosen for the modern implementation.
- **Future enhancements:** improvements that did not necessarily exist in the original game.

A modern accessibility or performance target must not be presented as a historical feature of Restaurant City.

## 2. Existing systems reused

- `ui_navigation_profiles`: viewport, coordinate system, input modes and accessibility rules.
- `ui_screen_definitions`: screen-specific viewport and presentation rules.
- `asset_delivery_profiles`: loading strategy and cache policy.
- `asset_metadata` and `asset_variants`: source dimensions, file size, frame data and derived resources.
- `simulation_profiles`, `simulation_ticks` and `simulation_session_metrics`: simulation behavior and timing.
- `api_contract_versions` and client registrations: build/runtime compatibility boundary.
- Existing evidence records: traceability for every historical claim and test observation.

This block adds quality-management and measurement records without duplicating the existing screen, asset or simulation catalogs.

## 3. New tables

| Table | Responsibility |
|---|---|
| `runtime_platform_profiles` | Exact target platform, runtime, browser engine, input and viewport range. |
| `accessibility_requirements` | Testable keyboard, visual, audio, motion, focus and assistive-technology requirements. |
| `accessibility_profile_requirements` | Implementation and verification status per navigation profile. |
| `performance_budgets` | Proposed/approved thresholds for startup, frame time, memory, assets, network and simulation. |
| `performance_test_runs` | Reproducible benchmark execution and environment. |
| `performance_measurements` | Raw or summarized measurements with units and percentiles. |
| `compatibility_test_cases` | Reusable cross-platform test definitions. |
| `compatibility_test_results` | Results tied to exact game version and platform profile. |
| `asset_performance_profiles` | Per-platform loading and optimization policy for an asset. |
| `runtime_quality_issues` | Defects and regressions with severity, status and evidence. |

## 4. Accessibility test areas

The requirements catalog can cover:
- keyboard navigation and visible focus;
- pointer and touch target behavior;
- screen-reader names and semantic roles;
- contrast, text scaling and non-color status cues;
- captions or equivalent information for meaningful audio;
- reduced motion and avoidance of unnecessary flashing;
- clear instructions, consistent controls and recoverable errors;
- language direction, text expansion and localized number/date display.

These are modern reconstruction criteria. Each requirement needs a concrete test method and status; an empty profile is not proof of accessibility.

## 5. Performance measurement

Do not set arbitrary targets before measuring a working build. The schema supports budgets for:
- startup and screen load time;
- frame time and frame rate;
- memory footprint;
- asset and network bytes;
- request counts and long tasks;
- simulation tick duration;
- concurrent audio voices.

Every benchmark should record the tested commit/build, platform profile, environment, scenario, measurement units and sample/percentile. Compare like with like: different devices or runtime versions should not be merged into a single unexplained average.

## 6. Compatibility matrix

A compatibility result is valid only for the exact combination of:
- game build;
- operating system and browser/runtime;
- viewport class;
- input capabilities;
- test case and test-run identifier.

A result from one browser or build must not be generalized to all platforms. Unsupported combinations should be recorded explicitly rather than silently treated as passing.

## 7. Asset and rendering optimization

The runtime may use lazy loading, caching, preloading, responsive variants and controlled asset budgets. These are reconstruction implementation choices unless corroborated by a preserved historical build.

Keep original files immutable. Derived assets need their own hashes, transformation metadata, parent-variant relation and rights status. Optimization must not alter source evidence or change object geometry/appearance without a documented reason.

The existing 0.9.143a rendering notes document a 760×600 stage for that build and specific isometric rendering behavior. They do not establish a universal resolution or performance target for all 2009–2012 versions.

## 8. Historical evidence limits

The inspected 0.9.143a client is evidence for its own stage dimensions, rendering and movement implementation. It does not provide a complete compatibility matrix, measured frame rate, memory budget, browser support policy or accessibility conformance report for every historical release.

All such missing values remain unset until a reproducible source or measurement is obtained.

## 9. Acceptance and validation

1. Apply migrations after the referenced Phase 2 tables on a clean PostgreSQL database.
2. Verify all platform/version and asset/delivery references.
3. Define a minimum test matrix for desktop and mobile-sized viewports.
4. Add keyboard, focus, contrast, text scaling, audio and reduced-motion checks.
5. Run repeatable performance benchmarks on recorded hardware/runtime configurations.
6. Establish budgets from measured baselines and explicit product goals.
7. Test asset loading, cache invalidation and fallback behavior.
8. Run compatibility tests against exact builds and platform profiles.
9. Confirm all historical claims cite evidence and all modern requirements are labeled as reconstruction targets.

**Completion criterion for this block:** schema and documentation are published and retrievable. Accessibility implementation, benchmarks, compatibility runs, runtime issue triage and PostgreSQL validation remain pending. Phase 2 remains in progress.
