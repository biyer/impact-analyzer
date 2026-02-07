# Risk Scoring Guide

## Scoring Matrix

Each factor is scored 1-4. The overall risk is the **maximum** of all individual scores.

### Blast Radius
| Score | Criteria |
|-------|----------|
| 1 - Low | 1-3 files directly depend on the target |
| 2 - Medium | 4-10 files directly depend on the target |
| 3 - High | 11-25 files directly depend on the target |
| 4 - Critical | 25+ files directly depend on the target, or target is a core utility/shared module |

### API Breakage
| Score | Criteria |
|-------|----------|
| 1 - Low | No API changes, or internal-only changes |
| 2 - Medium | API changes behind versioning, non-breaking additions |
| 3 - High | Public API modifications with backward compatibility maintained |
| 4 - Critical | Breaking changes to public API, removed endpoints/fields, changed response formats |

### Test Coverage
| Score | Criteria |
|-------|----------|
| 1 - Low | >80% of affected code paths have test coverage |
| 2 - Medium | 50-80% of affected code paths have test coverage |
| 3 - High | 20-50% of affected code paths have test coverage |
| 4 - Critical | <20% coverage, or no tests exist for critical paths |

### Data Risk
| Score | Criteria |
|-------|----------|
| 1 - Low | Read-only operations, no data mutations |
| 2 - Medium | New write paths added, existing data untouched |
| 3 - High | Schema changes, new migrations required |
| 4 - Critical | Data migration on existing records, potential data loss, irreversible schema changes |

### Reversibility
| Score | Criteria |
|-------|----------|
| 1 - Low | Instant rollback possible (feature flag, config change) |
| 2 - Medium | Easy rollback (revert commit, redeploy previous version) |
| 3 - High | Complex rollback (database rollback migration needed, cache invalidation) |
| 4 - Critical | Irreversible (data migration already run, external systems notified, users affected) |

## Risk Level Labels

| Overall Score | Label | Action Required |
|---------------|-------|-----------------|
| 1 | LOW | Proceed with normal review |
| 2 | MEDIUM | Ensure tests pass, get one reviewer |
| 3 | HIGH | Thorough review required, staged rollout recommended |
| 4 | CRITICAL | Architecture review required, rollback plan mandatory |
