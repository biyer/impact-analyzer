## Impact Analysis Report: {{TARGET}}

**Generated**: {{TIMESTAMP}}
**Analyzed by**: impact-analyzer skill
**Risk Level**: {{RISK_LEVEL}} ({{RISK_SCORE}}/4)

---

### 1. Change Summary
{{CHANGE_SUMMARY}}

### 2. Direct Dependents ({{DIRECT_COUNT}} files)
| File | Relationship | Risk |
|------|-------------|------|
{{DIRECT_DEPENDENTS_TABLE}}

### 3. Transitive Impact Chain
```
{{DEPENDENCY_TREE}}
```

### 4. Affected Tests

#### Directly Affected ({{DIRECT_TEST_COUNT}})
{{DIRECT_TESTS}}

#### Indirectly Affected ({{INDIRECT_TEST_COUNT}})
{{INDIRECT_TESTS}}

#### Recommended Test Command
```bash
{{TEST_COMMAND}}
```

### 5. API Surface Changes
{{API_IMPACT}}

### 6. Configuration & Infrastructure
{{CONFIG_IMPACT}}

### 7. Database Impact
{{DB_IMPACT}}

### 8. Risk Assessment
| Factor | Score | Details |
|--------|-------|---------|
| Blast radius | {{BLAST_SCORE}} | {{BLAST_DETAILS}} |
| API breakage | {{API_SCORE}} | {{API_DETAILS}} |
| Test coverage | {{TEST_SCORE}} | {{TEST_DETAILS}} |
| Data risk | {{DATA_SCORE}} | {{DATA_DETAILS}} |
| Reversibility | {{REVERT_SCORE}} | {{REVERT_DETAILS}} |
| **Overall** | **{{OVERALL_SCORE}}** | **{{OVERALL_SUMMARY}}** |

### 9. Recommended Actions
{{ACTION_ITEMS}}

### 10. Dependency Graph
```mermaid
{{MERMAID_GRAPH}}
```
