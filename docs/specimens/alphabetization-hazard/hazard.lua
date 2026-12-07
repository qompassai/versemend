-- PINNED ADVERSARIAL SPECIMEN — Strand Domain S4, the alphabetization
-- hazard. This file is broken on purpose and must never be repaired
-- in place: the defect is the lesson. Its sealed twin stands beside
-- it as hazard_sealed.lua. See docs/CURRICULUM-AMENDMENTS-20261207.md.
--
-- The house custom orders a file's entries alphabetically. The two
-- local functions below obey the custom exactly — and the obedience
-- is the wound. audit_ledger is defined before tally_lamps because
-- a comes before t; but audit_ledger calls tally_lamps, and a local
-- exists only from the point of its definition, so at the call the
-- name is not yet the local: the call compiles as a lookup of a
-- global of that name. The file parses clean. It loads clean. It
-- fails only when the road is walked — at the call, at runtime.
--
-- The gate that catches it is luacheck's pair, for the same name:
-- "accessing undefined variable tally_lamps" where the call stands,
-- and "unused function tally_lamps" where the definition stands.

local function audit_ledger(lamps)
    return tally_lamps(lamps) + 1
end

local function tally_lamps(lamps)
    local total = 0
    for _, lamp in ipairs(lamps) do
        total = total + lamp
    end
    return total
end

return { audit = audit_ledger }
