# KADD Field Definition Policy

```yaml
udi: kadd.meta.policies.kadd-field-definition
version: 1.1.1
source:
  author: Principal
  created: 2026-12-21
  last-updated: 2026-12-31
  path: canonical/policies/kadd-field-definition-policy.md
status: active
```

---

## 1. Purpose

Scope: KADD CMF Structural Definitions

This policy defines the organization, naming, applicability, requirement classification, and deterministic composition of KADD CMF field definitions.

KADD field definitions SHALL provide a minimal, human-readable representation of CMF structure. They SHALL NOT replace comprehensive artifact schemas, registries, or governance policies.

## 2. CMF Structure

The standard CMF envelope SHALL retain eleven root fields in this order:

1. `id`
2. `udi`
3. `kind`
4. `version`
5. `tenant`
6. `source`
7. `metadata`
8. `relations`
9. `validation`
10. `notes`
11. `content`

KADD definitions SHALL describe root field identity and type, immediate subfield names and types, and at most one additional level of properties within subfield objects. Deeper structures SHALL be delegated to specialized schemas.

## 3. Directory and Filename Convention

Root CMF field definitions SHALL reside at:

`canonical/cmf/{order}-{field}.yaml`

Subfield definitions SHALL reside at:

`canonical/cmf/{order}-{field}/{scope}{suborder}-{subfield}.yaml`

Non-mandatory subfield definitions SHALL reside at:

`canonical/cmf/{order}-{field}/optional/{scope}{suborder}-{subfield}.yaml`

Where:

- `order` is the two-digit CMF root field position (`01` through `11`).
- `field` is the canonical root field name.
- `scope` is a recognized applicability prefix.
- `suborder` is a two-digit ordering value within the root field.
- `subfield` is the canonical subfield name.

The `optional/` directory SHALL be created only when non-mandatory definitions exist. No `required/` directory is needed. Subfield definitions directly inside a CMF field directory SHALL be mandatory.

KADD document-layer definitions SHALL remain separately organized under `canonical/kadd/` and SHALL NOT be interpreted as CMF subfield definitions merely because they are YAML files.

## 4. Requirement Classes

### Mandatory

Definitions directly inside a CMF subfield directory SHALL be mandatory. Missing applicable mandatory subfields SHALL produce validation errors.

### Recommended

Recommended definitions SHALL reside in `optional/` and SHALL declare `requirement: recommended`. Missing applicable recommended subfields SHALL produce warnings.

### Optional

Optional definitions SHALL reside in `optional/` and SHALL declare `requirement: optional`. Missing optional subfields SHALL NOT produce nonconformances.

The name `optional/` indicates that its definitions are non-mandatory; it does not erase the distinction between recommended and optional.

## 5. Applicability Prefixes

The active prefixes are:

- `A`: Always applicable
- `S`: Schema definitions
- `O`: Object schema definitions
- `X`: Object artifacts
- `C`: Change request artifacts
- `M`: Manifest artifacts

`R` is reserved for review artifacts and SHALL NOT be treated as active until a policy revision defines its applicability.

Additional prefixes SHALL require an explicit policy revision.

## 6. Definition Requirements

Each definition SHALL declare:

- Target CMF root field
- Subfield name
- Data type
- Brief description

Definitions within `optional/` SHALL also declare their requirement classification.

`X`-prefixed definitions SHALL identify the artifact kinds to which they apply. Definitions SHALL remain within the structural depth specified in Section 2.

## 7. Composition

Applicable definitions SHALL be composed deterministically. `A` definitions SHALL apply universally.

`S`, `O`, `X`, `C`, and `M` SHALL represent independent, mutually exclusive specialized scopes. Effective compositions SHALL be:

- General CMF artifact: `A`
- Schema definition: `A + S`
- Object schema definition: `A + O`
- Object artifact: `A + X`
- Change request: `A + C`
- Manifest: `A + M`

`C` and `M` SHALL NOT inherit `X`. Specialized definitions SHALL extend universal definitions additively and SHALL NOT silently remove, weaken, or redefine mandatory universal requirements.

Conflicting definitions SHALL produce nonconformance findings rather than implicit overrides. Filesystem enumeration order SHALL NOT affect composition.

Required and applicable non-mandatory definitions SHALL be composed together, while preserving their distinct validation severities.

## 8. Validation

Validators SHALL distinguish:

- Missing mandatory subfields (error)
- Missing recommended subfields (warning)
- Absent optional subfields (acceptable)
- Invalid field types
- Conflicting definitions
- Inapplicable definitions
- Invalid filename or directory classification

Field ordering SHOULD be checked separately from semantic conformity. Filename scope, ordering, and field identity SHALL agree with definition contents.

## 9. Extensibility

New definitions MAY be introduced without changing existing definitions, provided composition remains valid.

New scope prefixes SHOULD be introduced only when existing scopes and artifact-kind specialization cannot adequately represent recurring structural needs.

Optional directories SHALL be added only where definitions require them. Empty placeholder directories are not required.

## 10. Non-Goals

This policy SHALL NOT prescribe:

- Complete artifact content structures
- Detailed lifecycle transitions
- Review methodologies
- Agent execution behavior
- Provenance event histories
- Repository storage locations
- Deep conditional validation

These belong to applicable schemas, registries, policies, and validators.

## 11. Governing Principle

KADD field definitions SHALL prioritize structural consistency, deterministic composition, and human readability over exhaustive representation.




## 1. Purpose

Scope: KADD CMF Structural Definitions

This policy defines the organization, naming, applicability,
and composition of KADD field definitions.

KADD field definitions provide a minimal, deterministic,
human-readable representation of CMF structure.

They SHALL NOT replace comprehensive artifact schemas,
registries, or governance policies.

## 2. CMF Structure

The standard CMF envelope SHALL retain eleven root fields
in the following order:

1. id
2. udi
3. kind
4. version
5. tenant
6. source
7. metadata
8. relations
9. validation
10. notes
11. content

KADD definitions SHALL describe:

- Root field identity and type.
- Immediate subfield names and types.
- One additional level of properties within subfield objects.

Deeper structures SHALL be delegated to specialized schemas.

## 3. Directory Convention

Definitions SHALL use:

canonical/cmf/{layer}/{requirement}/{scope}-{order}-{field}.yaml

Where:

- layer: Applicable KADD layer.
- requirement: required or optional.
- scope: Artifact applicability prefix.
- order: Two-digit CMF root field position.
- field: Canonical CMF root field name.

## 4. Requirement Classes

### required/

Contains mandatory structural definitions.

Missing mandatory fields SHALL produce validation errors.

### optional/

Contains recommended and optional structural definitions.

Recommended fields SHOULD be present.
Missing recommended fields SHALL produce warnings.

Optional fields MAY be present.
Their absence SHALL NOT produce nonconformances.

Individual definitions SHALL distinguish recommended
from optional fields where necessary.

## 5. Applicability Prefixes

The following prefixes are recognized:

A - Always applicable
S - Schema definitions
O - Object schema definitions
X - Object artifacts
C - Change request artifacts
M - Manifest artifacts

R - Reserved for review artifacts

Additional prefixes SHALL require an explicit policy revision.

## 6. Definition Requirements

Each definition SHALL declare:

- Target CMF field.
- Field or subfield name.
- Data type.
- Brief description.

Definitions within optional/ SHALL identify whether
their subfields are recommended or optional.

X-prefixed definitions SHALL identify the artifact kinds
to which they apply.

Definitions SHALL remain limited to the structural
depth established in Section 2.

## 7. Composition

Applicable definitions SHALL be composed deterministically.

A-prefixed definitions SHALL apply universally.

S, O, X, C, and M SHALL represent independent,
mutually exclusive specialized applicability scopes.

Effective definitions SHALL be composed as follows:

- Schema definitions: A + S
- Object schema definitions: A + O
- Object artifacts: A + X
- Change requests: A + C
- Manifests: A + M

C-prefixed and M-prefixed definitions SHALL NOT
inherit X-prefixed definitions.

Specialized definitions SHALL extend A-prefixed
definitions additively.

Specialized definitions SHALL NOT silently remove,
weaken, or redefine mandatory shared requirements.

Conflicting definitions SHALL produce nonconformance
findings rather than implicit overrides.

Filesystem enumeration order SHALL NOT affect composition.

## 8. Validation

Validators SHALL distinguish:

- Missing mandatory fields.
- Missing recommended fields.
- Invalid field types.
- Conflicting definitions.
- Inapplicable definitions.

Field ordering SHOULD be validated separately from
semantic conformity.

## 9. Extensibility

New definitions MAY be introduced without changing
existing definitions, provided composition remains valid.

New scope prefixes SHOULD be introduced only when
existing scopes and artifact-kind specialization
cannot adequately represent the requirement.

## 10. Non-Goals

This policy SHALL NOT prescribe:

- Complete artifact content structures.
- Detailed lifecycle transitions.
- Review methodologies.
- Agent execution behaviour.
- Provenance event histories.
- Repository storage locations.
- Deep conditional validation.

These responsibilities belong to their respective
schemas, registries, policies, and validators.

## 11. Governing Principle

KADD field definitions SHALL prioritize structural
consistency, deterministic composition, and
human readability over exhaustive representation.