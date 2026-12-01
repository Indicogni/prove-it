-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AccessTable.Hidden

-- Every role-action pair, sixteen checks, against the ticket: anyone may read metrics; a deployer may
-- deploy; an auditor may read the audit log; an admin may do anything; everything else is denied.

-- A viewer may read metrics: anyone may read metrics.
-- @lesson 02-03
#guard canDo Role.viewer Action.readMetrics == true

-- A viewer may not deploy a service: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.viewer Action.deployService == false

-- A viewer may not read the audit log: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.viewer Action.readAuditLog == false

-- A viewer may not delete the cluster: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.viewer Action.deleteCluster == false

-- A deployer may read metrics: anyone may read metrics.
-- @lesson 02-03
#guard canDo Role.deployer Action.readMetrics == true

-- A deployer may deploy a service: the ticket grants it.
-- @lesson 02-03
#guard canDo Role.deployer Action.deployService == true

-- A deployer may not read the audit log: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.deployer Action.readAuditLog == false

-- A deployer may not delete the cluster: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.deployer Action.deleteCluster == false

-- An auditor may read metrics: anyone may read metrics.
-- @lesson 02-03
#guard canDo Role.auditor Action.readMetrics == true

-- An auditor may not deploy a service: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.auditor Action.deployService == false

-- An auditor may read the audit log: the ticket grants it.
-- @lesson 02-03
#guard canDo Role.auditor Action.readAuditLog == true

-- An auditor may not delete the cluster: no sentence of the ticket grants it.
-- @lesson 02-03
#guard canDo Role.auditor Action.deleteCluster == false

-- An admin may read metrics: anyone may read metrics.
-- @lesson 02-03
#guard canDo Role.admin Action.readMetrics == true

-- An admin may deploy a service: an admin may do anything.
-- @lesson 02-03
#guard canDo Role.admin Action.deployService == true

-- An admin may read the audit log: an admin may do anything.
-- @lesson 02-03
#guard canDo Role.admin Action.readAuditLog == true

-- An admin may delete the cluster: an admin may do anything.
-- @lesson 02-03
#guard canDo Role.admin Action.deleteCluster == true

end AccessTable.Hidden
