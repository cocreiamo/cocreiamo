/* The backward trace of a requirement: where it comes from.
 *
 * One definition for every repository of the organization (requirements/requirements-model.md,
 * rule 11): a requirement carries at least one `@Source`. A source is one of four kinds.
 * - clause: a clause of a standard, named by the standard and the clause number, never by
 *   the text of the clause (`standard`, `clause`).
 * - stakeholder: a stakeholder requirement of cocreiamo/architecture (`stakeholder`, its id).
 * - decision: a decision of the founder in decisions/ of cocreiamo/architecture (`decision`,
 *   its id, the name of its file without the extension). The id `unknown` means that no
 *   source has been found: the check warns until the founder resolves it.
 * - adr: an ADR of the repository itself (`adr`, its four-digit number, the start of the
 *   name of its file in docs/adr/), for a decision that belongs to one repository and is
 *   kept there, not in the architecture repository.
 *
 * Two more markers serve the models that trace clauses of standards (the compliance
 * matrices of cocreiamo/architecture):
 * - Applicability: whether a clause applies to the organization, and why.
 * - Example: a requirement that only shows the form of the others.
 */
package Traceability {

    enum def SourceKind {
        enum clause;
        enum 'stakeholder';
        enum decision;
        enum adr;
    }

    metadata def Source {
        :> annotatedElement : SysML::RequirementUsage;
        attribute kind : SourceKind [1];
        // The standard and the clause of the kind clause, for example "ISO/IEC/IEEE 29148:2018" and "5.2.5".
        attribute 'standard' : ScalarValues::String [0..1];
        attribute clause : ScalarValues::String [0..1];
        // The id of a stakeholder requirement of the architecture repository.
        attribute 'stakeholder' : ScalarValues::String [0..1];
        // The id of a decision of the architecture repository, or "unknown".
        attribute decision : ScalarValues::String [0..1];
        // The number of an ADR of the repository itself, for example "0015".
        attribute adr : ScalarValues::String [0..1];
    }

    // Whether a clause applies to the organization: applies as written, applies
    // only in part or with changes (tailored), does not apply (notApplicable), or is
    // not yet decided (toDecide).
    enum def ApplicabilityKind {
        enum applies;
        enum tailored;
        enum notApplicable;
        enum toDecide;
    }

    // Whether a clause applies to the organization, and why. A requirement
    // that stands for a clause that does not apply keeps its rationale here.
    metadata def Applicability {
        :> annotatedElement : SysML::RequirementUsage;
        attribute applicability : ApplicabilityKind [1];
        attribute rationale : ScalarValues::String [1];
    }

    enum def RequirementType {
        enum functional;
        enum quality;
        enum 'constraint';
        enum 'interface';
    }

    // Only a stakeholder requirement has a priority.
    enum def Priority {
        enum essential;
        enum important;
        enum desirable;
    }

    // The attributes of a requirement beyond its source (requirements/requirements-model.md,
    // rule 13): why it exists, what kind it is, how much it matters to a stakeholder, and
    // the risk it answers. All are optional in the library; a repository that opts in
    // (`requirements:trace --require-attributes`) requires `rationale` and `type`.
    metadata def Characteristics {
        :> annotatedElement : SysML::RequirementUsage;
        // Why the requirement exists, in one sentence; the source says where it comes from.
        attribute rationale : ScalarValues::String [0..1];
        attribute 'type' : RequirementType [0..1];
        // Only on a stakeholder requirement.
        attribute priority : Priority [0..1];
        // The id of a risk record (the name of its file in risks/ of cocreiamo/architecture).
        attribute risk : ScalarValues::String [0..1];
    }

    // Marks a requirement that only shows the form of the others. The check
    // reads its source like any other, but a matrix does not count it.
    metadata def Example {
        :> annotatedElement : SysML::RequirementUsage;
    }
}
