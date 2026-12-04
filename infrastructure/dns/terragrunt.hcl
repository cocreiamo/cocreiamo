# The zones and their records are in the cells of their tenants (ADR-0022). Nothing is described here any more: the unit keeps its state
# only to forget what the cells hold now (removed.tf). When every cell has
# been applied, the unit and its state object are deleted by the founder.

include "root" {
  path = find_in_parent_folders("root.hcl")
}
