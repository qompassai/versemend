-- THE SEALED TWIN — Strand Domain S4, the alphabetization hazard,
-- repaired. Same lamps, same ledger, same two functions as the
-- pinned specimen beside it (hazard.lua); the only change is the
-- order of the definitions. tally_lamps now stands before the
-- function that calls it, because dependency order wins where the
-- language requires it: the house custom orders a file's entries
-- alphabetically, and yields — by name, in the open — wherever a
-- definition must precede its use. luacheck is silent on this file,
-- and the audit runs: audit({ 1, 2 }) == 4.

local function tally_lamps(lamps)
    local total = 0
    for _, lamp in ipairs(lamps) do
        total = total + lamp
    end
    return total
end

local function audit_ledger(lamps)
    return tally_lamps(lamps) + 1
end

return { audit = audit_ledger }
