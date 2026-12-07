-- All in-game text that is not level data: the Keeper's conversation,
-- the hall's furniture, the chronicle, the codex. One home, so the
-- sanitization sweep has one throat to seize. The world is sealed:
-- its only imports are principles, and the craft itself — the old
-- tongue, Lua — which is the subject and is named as such.
local Content = {}

Content.game_title = "VERSEMEND"
Content.game_subtitle = "The Spellwright's Guild"
Content.course_name = "The Old Tongue — a course in Tiger Style Lua"

Content.motion_prompt = {
    title = "Before the lamps are lit",
    lines = {
        "This hall can move gently, or hold still. Both tell the",
        "same story; choose the one your eyes prefer. You can",
        "change your mind at the title screen, at any time.",
    },
    full = "Motion: full",
    reduced = "Motion: reduced",
}

Content.title = {
    begin = "Begin the Journey",
    continue_journey = "Continue the Journey",
    codex = "The Codex",
    motion_full = "Motion: full",
    motion_reduced = "Motion: reduced",
    note = "A course in the old tongue, kept by the guild of spellwrights.",
}

Content.arrival = {
    {
        speaker = "The Keeper of Lamps",
        lines = {
            "You came. Good. I am the Keeper of Lamps, and this",
            "hall is lit by written fire — every lamp in the",
            "parishes burns because an inscription says so, in",
            "the old tongue, Lua.",
        },
    },
    {
        speaker = "The Keeper of Lamps",
        lines = {
            "The inscriptions are failing, Apprentice. Not from",
            "malice, and rarely from ignorance of the parts. They",
            "fail at their seams — where a value was trusted",
            "without being received.",
        },
    },
    {
        speaker = "The Keeper of Lamps",
        lines = {
            "I will teach you my craft: what is lit, what is",
            "dark, and what merely looks lit. Work the commissions",
            "on the board. Prove each one at the gate, in running",
            "code, in front of witnesses. That is the whole law",
            "of this hall.",
        },
    },
    {
        speaker = "The Keeper of Lamps",
        lines = {
            "And know this before you begin: when the kingdom",
            "wins anyway, you will wake here, and everything you",
            "have learned will still be yours. We call it",
            "backlash. It charges time. Never knowledge.",
        },
    },
}

Content.hub = {
    board_title = "The Commission Board",
    board_note = "Domain 1 — Values & the two truths, kept by the Keeper of Lamps.",
    sealed_mark = "sealed",
    practice_mark = "sealed — practice at the yard",
    boss_locked = "The Hollow Guest — silent until the three works are sealed",
    boss_open = "The Hollow Guest — the boss of Domain 1",
    keeper_idle = {
        "The lamps that are lit, I can count. The lamps that",
        "merely look lit are your education.",
    },
    codex_button = "The Codex",
    chronicle_button = "The Chronicle",
    guest_book_button = "The Guest Book",
    inn_desk_button = "The Inn Desk",
    letter_box_button = "The Letter Box",
    mirror_room_button = "The Mirror Room",
    ferry_button = "The Ferry",
    domain_tab_d1 = "D1",
    domain_tab_d2 = "D2",
    domain_tab_d3 = "D3",
    domain_tab_d4 = "D4",
    domain_tab_d5 = "D5",
    domain_tab_d6 = "D6",
    domain_tab_d7 = "D7",
    domain_tab_d8 = "D8",
    timetable_button = "The Timetable",
    customs_house_button = "Customs House",
    key_room_button = "Key Room",
    board_note_d2 = "Domain 2 — Tables, the one structure, kept by the Registrar.",
    board_note_d3 = "Domain 3 — Functions & closures, kept by the Keeper of Lamps.",
    boss_locked_d2 = "The Borderless Inn — silent until the three works are sealed",
    boss_open_d2 = "The Borderless Inn — the boss of Domain 2",
    boss_locked_d3 = "The Guest Who Stayed — silent until the three works are sealed",
    boss_open_d3 = "The Guest Who Stayed — the boss of Domain 3",
    board_note_d4 = "Domain 4 — Metatables & metamethods, kept by the Keeper of Mirrors.",
    boss_locked_d4 = "The Mirror That Answers — silent until the three works are sealed",
    boss_open_d4 = "The Mirror That Answers — the boss of Domain 4",
    board_note_d5 = "Domain 5 — Iterators & the generic for, kept by the Ferryman.",
    boss_locked_d5 = "The Stair That Forgets Its Steps — silent until the three works are sealed",
    boss_open_d5 = "The Stair That Forgets Its Steps — the boss of Domain 5",
    domain_locked_note_d5 = "Domain 5 waits on the fourth seal: the Mirror That Answers has not fallen.",
    board_note_d6 = "Domain 6 — Coroutines, kept by the Ferryman.",
    boss_locked_d6 = "The Ferryman Asleep — silent until the three works are sealed",
    boss_open_d6 = "The Ferryman Asleep — the boss of Domain 6",
    domain_locked_note_d6 = "Domain 6 waits on the fifth seal: the Stair That Forgets Its Steps has not fallen.",
    board_note_d7 = "Domain 7 — Strings & patterns, kept by the Weaver.",
    boss_locked_d7 = "The Weaver's Snare — silent until the three works are sealed",
    boss_open_d7 = "The Weaver's Snare — the boss of Domain 7",
    domain_locked_note_d7 = "Domain 7 waits on the sixth seal: the Ferryman Asleep has not fallen.",
    board_note_d8 = "Domain 8 — Modules, packages & environments, kept by the Registrar.",
    boss_locked_d8 = "The House of Borrowed Rooms — silent until the three works are sealed",
    boss_open_d8 = "The House of Borrowed Rooms — the boss of Domain 8",
    domain_locked_note_d8 = "Domain 8 waits on the seventh seal: the Weaver's Snare has not fallen.",
    domain_locked_note = "Domain 1 stands first: the Hollow Guest has not fallen.",
}

Content.inn_desk = {
    title = "The Inn Desk",
    closed_lines = {
        "The inn at the parish edge takes its guests by the",
        "old book, and the old book counts the house by its",
        "border: a room standing empty in the middle of the",
        "wing makes guests vanish from the count while they",
        "sleep.",
        "",
        "When the Innkeeper's Keys are kept — the Borderless",
        "Inn faced, the technique sealed — this desk will be",
        "kept by your own library, and its count will be a",
        "kept thing.",
    },
    open_intro = {
        "The desk is kept now by your own Innkeeper's Keys —",
        "the program you proved at the gate, working at the",
        "door. Three rooms, kept exactly. Ask after a guest,",
        "or let them a room:",
    },
    broken_lines = {
        "The kept keys do not turn. The inscription in the",
        "chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Borderless",
        "Inn again, and the desk will keep itself once more.",
    },
    let_room = "is let room %d.",
    given_back = "has given the room back.",
    full = "The inn is full — the count was kept, and no room was invented.",
    house_line = "The house: %s",
    back = "Return to the Hall",
}

Content.letter_box = {
    title = "The Letter Box",
    closed_lines = {
        "The parish letter box stands by the Keeper's plate,",
        "its lists empty. Letters come and go, but no hand",
        "keeps the subscriptions — who hears the bell, in",
        "what order, and what becomes of a round whose",
        "bearer fails on the road.",
        "",
        "When the Sealed Letter Kit is kept — the Guest Who",
        "Stayed faced, the technique sealed — this box will",
        "be kept by your own library, and its bell rung by",
        "your own rounds.",
    },
    open_intro = {
        "The box is kept now by your own Sealed Letter Kit — the",
        "program you proved at the gate, working at the door.",
        "Press a name to strike a resident off the bell list, or",
        "take them up again; the bell rings for whoever hears it:",
    },
    broken_lines = {
        "The kept kit does not turn. The inscription in the",
        "chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Guest Who",
        "Stayed again, and the box will keep itself once",
        "more.",
    },
    hears = "hears the bell",
    deaf = "does not hear the bell",
    took_up = "takes up the bell-rope again.",
    let_go = "lets the bell-rope go.",
    back = "Return to the Hall",
}

Content.mirror_room = {
    title = "The Mirror Room",
    closed_lines = {
        "A narrow room off the hall, kept by the Keeper of",
        "Mirrors, and bare: a frame on the wall with nothing",
        "in it, three stools, and dust in the shape of an",
        "argument nobody finished.",
        "",
        "When the Answering Mirror is kept — the Mirror That",
        "Answers faced, the technique sealed — this room will",
        "be kept by your own mirror, and its creatures",
        "counted by your own classes.",
    },
    open_intro = {
        "The room is kept now by your own Answering Mirror — the",
        "program you proved at the gate, working at the door: state",
        "on the instance, law on the class, the mirror itself locked.",
        "Press a creature and watch whose count moves:",
    },
    broken_lines = {
        "The kept mirror does not answer. The inscription in",
        "the chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Mirror That",
        "Answers again, and the room will keep itself once",
        "more.",
    },
    creatures = {
        {
            name = "Pip",
            species = "Sprite",
            line = "preens in the glass, pleased to be counted exactly once.",
        },
        {
            name = "Moss",
            species = "Beast",
            line = "regards the glass with grave suspicion, and its own count.",
        },
        {
            name = "Vex",
            species = "MirrorBeast",
            line = "grins at its reflection, which grins on its own tally.",
        },
    },
    touched = "touched",
    back = "Return to the Hall",
}

Content.ferry = {
    title = "The Ferry",
    closed_lines = {
        "Below the hall, the river runs, and a flat ferry",
        "waits at its rope, unkept: its crossings are made by",
        "habit, and habit loses count — a passenger carried",
        "twice, a crate left standing in the rain.",
        "",
        "When the Ferryman's Token is kept — the Stair That",
        "Forgets Its Steps faced, the technique sealed — this",
        "ferry will be kept by your own toolkit, and every",
        "crossing will state its length.",
    },
    open_intro = {
        "The ferry is kept now by your own Ferryman's Token —",
        "the program you proved at the gate, working at the",
        "rope. The crossing is woven by your interleave: a",
        "passenger, a crate, a passenger. Press a name:",
    },
    broken_lines = {
        "The kept token does not turn. The inscription in the",
        "chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Stair That",
        "Forgets Its Steps again, and the ferry will keep",
        "itself once more.",
    },
    order_label = "The crossing, in the Ferryman's order:",
    bound_line = "The journey states its length: %d crossings, of a proclaimed bound of %d.",
    crosses = "crosses the river.",
    crossed = "crossed",
    back = "Return to the Hall",
}

Content.guest_book = {
    title = "The Guest Book",
    closed_lines = {
        "The hall's guest book lies open, and no entry in it",
        "can be trusted: the attendant serves from memory,",
        "and fails on any name the old ledger does not hold.",
        "",
        "When the Guest Ledger is kept — the Hollow Guest",
        "faced, the technique sealed — this book will be kept",
        "by your own ledger, and an absent name will be",
        "received here as calmly as it is at the gate.",
    },
    open_intro = {
        "The book is kept now by your own Guest Ledger —",
        "the program you proved at the gate, working at",
        "the door. Ask after a guest:",
    },
    broken_lines = {
        "The kept ledger does not open. The inscription in",
        "the chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Hollow",
        "Guest again, and the book will keep itself",
        "once more.",
    },
    found_seat = "keeps seat %d.",
    lamp_lit = "Their lamp is lit.",
    lamp_dark = "Their lamp is dark — dark by choice, kept exactly as chosen.",
    absent = "the empty place",
    absent_note = "No crash. No blame. The absence was received.",
    back = "Return to the Hall",
}

Content.demo_intro = "Watch the mechanism work once, in the world."
Content.demo_next = "Continue"
Content.demo_to_editor = "To the writing surface"

Content.editor = {
    title_suffix = " — the writing surface",
    run_gate = "Run the Gate",
    contract = "The Contract",
    hints = "Hint",
    back = "Back to the Hall",
    token_note = "Token keys write the same tongue; the answer is never among them.",
}

Content.gate = {
    pass_title = "THE GATE OPENS",
    fail_title = "THE GATE HOLDS",
    record_note = "The gate's record is the evidence. It is written once, exactly, and may be re-walked at any time.",
    to_hall = "Return to the Hall",
    again = "Run the Gate Again",
}

Content.backlash = {
    title = "BACKLASH",
    intro = {
        "The lamps gutter along the parish road, and you wake",
        "at the hall with your draft exactly as you left it.",
        "Backlash is the kingdom's tuition: it charges time,",
        "never knowledge. Hear what the gate found:",
    },
    to_editor = "Return to the Writing Surface",
    to_hall = "Rest at the Hall",
}

Content.seal = {
    level = "The commission is sealed and entered in the chronicle.",
    boss = "The boss has fallen. Domain 1 is sealed.",
    boss_d2 = "The boss has fallen. Domain 2 is sealed.",
    boss_d3 = "The boss has fallen. Domain 3 is sealed.",
    boss_d4 = "The boss has fallen. Domain 4 is sealed.",
    boss_d5 = "The boss has fallen. Domain 5 is sealed.",
    boss_d6 = "The boss has fallen. Domain 6 is sealed.",
    boss_d7 = "The boss has fallen. Domain 7 is sealed.",
    boss_d8 = "The boss has fallen. Domain 8 is sealed.",
}

Content.codex_empty = {
    title = "The Codex",
    spread = "The spread: fourteen leaves, every one blank — honestly.",
    lines = {
        "Your codex is a book of blank pages, honestly kept.",
        "A technique is entered here only when its trial has",
        "been proved at a gate — never before, never on a",
        "promise.",
    },
}

Content.codex_d1 = {
    title = "Domain 1 — the technique is yours",
    spread = "The spread: leaf I is filled. Thirteen leaves wait, blank.",
    entry_title = "Absence is a value; receive it",
    lines = {
        "A function that can fail to find returns the documented",
        "absence, or nil with the reason named. The check lives",
        "at the call site, once. It works because the distance",
        "between a cause and its crash is where debugging",
        "budgets go to die.",
    },
    loot_line = "Kept in the grimoire: The Guest Ledger — the registry library.",
}

Content.codex_both = {
    spread = "The spread: leaves I and II are filled. Twelve leaves wait, blank.",
}

Content.codex_d2 = {
    title = "Domain 2 — the technique is yours",
    spread = "The spread: leaf II is filled. Thirteen leaves wait, blank.",
    entry_title = "Keep the count yourself",
    lines = {
        "A length you depend on is state you own. It works",
        "because an explicit count is a contract; a border",
        "is weather.",
    },
    loot_line = "Kept in the grimoire: The Innkeeper's Keys — the allocation library.",
}

Content.codex_many = {
    spread = "The spread: leaves I, II and III are filled. Eleven leaves wait, blank.",
}

Content.codex_d3 = {
    title = "Domain 3 — the technique is yours",
    spread = "The spread: leaf III is filled. Thirteen leaves wait, blank.",
    entry_title = "A closure keeps what it was born holding",
    lines = {
        "Know which variables your functions carry. It works",
        "because shared state is not wrong — *unnoticed*",
        "shared state is.",
    },
    loot_line = "Kept in the grimoire: The Sealed Letter Kit — the subscription library.",
}

Content.codex_all = {
    spread = "The spread: leaves I, II, III and IV are filled. Ten leaves wait, blank.",
}

Content.codex_five = {
    spread = "The spread: leaves I, II, III, IV and V are filled. Nine leaves wait, blank.",
}

Content.codex_six = {
    spread = "The spread: leaves I, II, III, IV, V and VI are filled. Eight leaves wait, blank.",
}

Content.codex_d6 = {
    title = "Domain 6 — the technique is yours",
    spread = "The spread: leaf VI is filled. Thirteen leaves wait, blank.",
    entry_title = "Check the shore before you push off.",
    lines = {
        "Look at what a resume will actually meet before",
        "you trust its answer: a dead task, a stale",
        "handle, a full queue. It works because the",
        "check is cheap and the crossing is not.",
    },
    loot_line = "Kept in the grimoire: The Timetable — the scheduler library.",
}

Content.codex_seven = {
    spread = "The spread: leaves I, II, III, IV, V, VI and VII are filled. Seven leaves wait, blank.",
}

Content.codex_eight = {
    spread = "The spread: leaves I, II, III, IV, V, VI, VII and VIII are filled. Six leaves wait, blank.",
}

Content.codex_d8 = {
    title = "Domain 8 — the technique is yours",
    spread = "The spread: leaf VIII is filled. Six leaves wait, blank.",
    entry_title = "Every load declares its room.",
    lines = {
        "A chunk runs in the environment it is handed",
        "and no other: state the room at every load —",
        "mode, room, and name — lend only what stands",
        "on the shelf, and strike a departed guest's",
        "room with its name. From here on, an implicit",
        "environment is a defect in the reading.",
    },
    loot_line = "Kept in the grimoire: The Ring of Room Keys — the plugin host.",
}

Content.codex_d7 = {
    title = "Domain 7 — the technique is yours",
    spread = "The spread: leaf VII is filled. Thirteen leaves wait, blank.",
    entry_title = "Anchor it, or call it a rumour.",
    lines = {
        "A pattern without anchors is a rumour about a",
        "string: it matches somewhere, in something, and",
        "swears to the whole. State the format's law,",
        "anchor at both ends, and let every refusal name",
        "the field that failed.",
    },
    loot_line = "Kept in the grimoire: The Weaver's Loom — the waybill library.",
}

Content.codex_d5 = {
    title = "Domain 5 — the technique is yours",
    spread = "The spread: leaf V is filled. Thirteen leaves wait, blank.",
    entry_title = "A journey states its length",
    lines = {
        "Know how a walk ends before you take it: order,",
        "ownership, and bound belong to the contract, not",
        "to hope. A bound stated can be held; a bound",
        "merely hoped for is the endless journey wearing",
        "a friendly face.",
    },
    loot_line = "Kept in the grimoire: The Ferryman's Token — the iteration toolkit.",
}

Content.codex_d4 = {
    title = "Domain 4 — the technique is yours",
    spread = "The spread: leaf IV is filled. Thirteen leaves wait, blank.",
    entry_title = "The mirror is not the guest",
    lines = {
        "A table is a guest. The mirror is how the guest is",
        "received: state belongs to the guest, law belongs",
        "to the house, and the mirror between them answers",
        "only what it carries.",
    },
    loot_line = "Kept in the grimoire: The Answering Mirror — the class library.",
}

Content.chronicle = {
    title = "The Guild Chronicle",
    empty = "Blank pages, honestly kept. An entry exists only when its proof has been seen.",
    d1l1 = "Domain 1, first work — The Census. Sealed at the gate.",
    d1l2 = "Domain 1, second work — The Two Truths. Sealed at the gate.",
    d1l3 = "Domain 1, third work — The Assayer's Scales. Sealed at the gate.",
    d1boss = "Domain 1, the boss — The Hollow Guest has fallen. The Guest Ledger is kept.",
    d2l1 = "Domain 2, first work — The One House. Sealed at the gate.",
    d2l2 = "Domain 2, second work — The Missing Plank. Sealed at the gate.",
    d2l3 = "Domain 2, third work — Three Walks. Sealed at the gate.",
    d2boss = "Domain 2, the boss — The Borderless Inn has fallen. The Innkeeper's Keys are kept.",
    d3l1 = "Domain 3, first work — The Lamp Stall. Sealed at the gate.",
    d3l2 = "Domain 3, second work — The Lamp Factory. Sealed at the gate.",
    d3l3 = "Domain 3, third work — The Sealed House. Sealed at the gate.",
    d3boss = "Domain 3, the boss — The Guest Who Stayed has fallen. The Sealed Letter Kit is kept.",
    d4l1 = "Domain 4, first work — First Reflection. Sealed at the gate.",
    d4l2 = "Domain 4, second work — The Doorkeeper. Sealed at the gate.",
    d4l3 = "Domain 4, third work — The Class Foundry. Sealed at the gate.",
    d4boss = "Domain 4, the boss — The Mirror That Answers has fallen. The Answering Mirror is kept.",
    d5l1 = "Domain 5, first work — By Hand. Sealed at the gate.",
    d5l2 = "Domain 5, second work — Windows and Chunks. Sealed at the gate.",
    d5l3 = "Domain 5, third work — The Iterable Inn. Sealed at the gate.",
    d5boss = "Domain 5, the boss — The Stair That Forgets Its Steps has fallen. The Ferryman's Token is kept.",
    d6l1 = "Domain 6, first work — First Crossing. Sealed at the gate.",
    d6l2 = "Domain 6, second work — The Timetable. Sealed at the gate.",
    d6l3 = "Domain 6, third work — The Ledger, Closed. Sealed at the gate.",
    d6boss = "Domain 6, the boss — The Ferryman Asleep has fallen. The Timetable is kept.",
    d7l1 = "Domain 7, first work — Reading the Loom. Sealed at the gate.",
    d7l2 = "Domain 7, second work — The Two Looms. Sealed at the gate.",
    d7l3 = "Domain 7, third work — The Printed Ledger. Sealed at the gate.",
    d7boss = "Domain 7, the boss — The Weaver's Snare has fallen. The Weaver's Loom is kept.",
    d8l1 = "Domain 8, first work — Rooms of the House. Sealed at the gate.",
    d8l2 = "Domain 8, second work — Borrowed Rooms. Sealed at the gate.",
    d8l3 = "Domain 8, third work — The Customs of Loading. Sealed at the gate.",
    d8boss = "Domain 8, the boss — The House of Borrowed Rooms has fallen. The Ring of Room Keys is kept.",
    closing = "The chronicle's next pages are blank — honestly. The road continues beyond this slice of the kingdom.",
}

Content.completion = {
    title = "DOMAIN 1 — SEALED",
    lines = {
        "The Keeper sets the Guest Ledger on the great table,",
        "beside the census you took on your first morning.",
        "",
        '"You receive what the world hands you, and you check',
        "it at the door. That is the first lamp of the course.",
        'The others are lit from it."',
    },
    to_title = "Return to the Title",
}

Content.completion_d2 = {
    title = "DOMAIN 2 — SEALED",
    lines = {
        "The Registrar sets the Innkeeper's Keys on the roll-",
        "room desk, beside the first roll you kept.",
        "",
        '"A register with holes in it cannot count itself. So',
        'the count is yours to keep — and now you keep it."',
    },
    to_title = "Return to the Title",
}

Content.completion_d3 = {
    title = "DOMAIN 3 — SEALED",
    lines = {
        "The Keeper sets the Sealed Letter Kit on the great",
        "table, beside the census and the roll.",
        "",
        '"A closure keeps what it was born holding. Mint',
        "your lamps deliberately, Apprentice, and name what",
        'they share — the parish runs on your wiring now."',
    },
    to_title = "Return to the Title",
}

Content.completion_d5 = {
    title = "DOMAIN 5 — SEALED",
    lines = {
        "The Ferryman sets his Token on the great table,",
        "beside the census, the roll, the letter kit, and",
        "the mirror.",
        "",
        '"A journey states its length, Apprentice. Walk',
        "nothing you cannot finish — and finish everything",
        'you walk. The river is yours now, both banks."',
    },
    to_title = "Return to the Title",
}

Content.timetable = {
    title = "The Timetable",
    closed_lines = {
        "At the ferry landing a great board stands, its",
        "rows chalked by habit: crossings with no keeper,",
        "tasks with no stated order, and cancellations",
        "nobody counted.",
        "",
        "When the Timetable is kept — the Ferryman Asleep",
        "faced, the technique sealed — this board will be",
        "kept by your own scheduler, and its ledger will",
        "say what actually ran.",
    },
    open_intro = {
        "The board is kept now by your own Timetable —",
        "the program you proved at the gate, working at",
        "the landing. Three ferry tasks wait on it: run",
        "the timetable, or cancel a task — its cleanup",
        "is counted, exactly once:",
    },
    broken_lines = {
        "The kept timetable does not turn. The inscription",
        "in the chronicle no longer runs — a later hand",
        "has overwritten the sealed draft. Seal the",
        "Ferryman Asleep again, and the board will keep",
        "itself once more.",
    },
    ledger_label = "The ledger:",
    trace_label = "The crossing, as it ran:",
    run_button = "Run the Timetable",
    cleanups = "cleanups",
    cancelled_line = "was cancelled; its cleanup is counted, exactly once.",
    ran_line = "The timetable has run.",
    back = "Return to the Hall",
}

Content.completion_d6 = {
    title = "DOMAIN 6 — SEALED",
    lines = {
        "The Ferryman wakes, reads the board, and sets",
        "his Timetable on the great table, beside the",
        "census, the roll, the letter kit, the mirror,",
        "and the token.",
        "",
        '"Check the shore before you push off,',
        "Apprentice. A resume is a promise — know what",
        'it will meet before you let it speak for you."',
    },
    to_title = "Return to the Title",
}

Content.customs_house = {
    title = "The Customs House",
    closed_lines = {
        "At the gorge road's end the customs house stands,",
        "its counter chalked with waybills nobody can",
        "check: a format kept in the clerks' heads, a",
        "stamp swung by habit, a ledger ruled by eye.",
        "",
        "When the Weaver's Loom is kept — the Weaver's",
        "Snare faced, the technique sealed — this house",
        "will be kept by your own Loom, and every waybill",
        "will answer to the one law.",
    },
    open_intro = {
        "The house is kept now by your own Loom — the",
        "program you proved at the gate, working at the",
        "counter. Three waybills off the morning cart.",
        "Lay the Loom on each:",
    },
    broken_lines = {
        "The kept loom does not turn. The inscription in",
        "the chronicle no longer runs — a later hand has",
        "overwritten the sealed draft. Seal the Weaver's",
        "Snare again, and the house will keep itself once",
        "more.",
    },
    verdict_in_order = "is in order.",
    struck = "struck — %d struck.",
    refused = "is refused: the %s fails.",
    fields_line = '%s to %s — %d @ %s — "%s"',
    sample_numbers = { "0042", "0017", "0023" },
    samples = {
        'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"',
        'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "unlisted silk and contraband"',
        'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.7.5 | "salt"',
    },
    back = "Return to the Hall",
}

Content.key_room = {
    title = "The Key Room",
    closed_lines = {
        "Off the guildhall's far end, the key room keeps",
        "the rings for the house of borrowed rooms: a",
        "board of hooks, most of them bare, and a book",
        "that trusts whichever hand wrote in it last.",
        "",
        "When the Ring of Room Keys is kept — the House",
        "of Borrowed Rooms faced, the technique sealed —",
        "this room will be kept by your own Host, and",
        "every guest will answer to the one ledger.",
    },
    open_intro = {
        "The room is kept now by your own Host — the",
        "program you proved at the gate, working at the",
        "key board. Three guests off the morning road.",
        "Try the ring on each:",
    },
    broken_lines = {
        "The kept host does not answer. The inscription",
        "in the chronicle no longer runs — a later hand",
        "has overwritten the sealed draft. Seal the",
        "House of Borrowed Rooms again, and the room",
        "will keep itself once more.",
    },
    verdict_working = "is at work in its room.",
    refused = "is refused at the door — %s",
    departed = "has departed: the name is struck, the room with it, and nothing of the guest remains.",
    fields_line = '%s answers: "%s" — the book holds %d name(s).',
    sample_numbers = { "Marlowe", "Vesper", "Ilex" },
    samples = {
        {
            name = "marlowe",
            grants = { "tostring" },
            source = 'return { greet = function() return "well met, and the road behind me" end }',
            call = "greet",
        },
        {
            name = "vesper",
            grants = { "tostring" },
            source = 'local bell = os.time() return { greet = function() return "well met" end }',
            call = "greet",
        },
        {
            name = "ilex",
            grants = { "tostring" },
            source = 'return { greet = function() return "well met" end }',
            call = "greet",
        },
    },
    back = "Return to the Hall",
}

Content.completion_d7 = {
    title = "DOMAIN 7 — SEALED",
    lines = {
        "The Weaver rises, takes the Loom from the",
        "counter, and sets it on the great table, beside",
        "the census, the roll, the letter kit, the",
        "mirror, the token, and the timetable.",
        "",
        '"Anchor it, or call it a rumour, Apprentice.',
        "The road's whole traffic runs on text — and now",
        'the text answers to a law you wrote."',
    },
    to_title = "Return to the Title",
}

Content.completion_d8 = {
    title = "DOMAIN 8 — SEALED",
    lines = {
        "The Registrar rises, takes the Ring of Room",
        "Keys from the key board, and sets it on the",
        "great table, beside the census, the roll, the",
        "letter kit, the mirror, the token, the",
        "timetable, and the loom.",
        "",
        '"Every load declares its room, Apprentice.',
        "A guest is a room you built and a name on a",
        'ledger you keep — and nothing else, ever."',
    },
    to_title = "Return to the Title",
}

Content.completion_d4 = {
    title = "DOMAIN 4 — SEALED",
    lines = {
        "The Keeper of Mirrors sets the Answering Mirror on",
        "the great table, beside the census, the roll, and",
        "the letter kit.",
        "",
        '"The mirror is not the guest, Apprentice. Shape the',
        "mirror and you shape every answer the house will",
        'ever give — so shape it deliberately."',
    },
    to_title = "Return to the Title",
}

Content.hub.domain_tab_d9 = "D9"
Content.hub.board_note_d9 = "Domain 9 — Error discipline & debugging, kept by the Clockmaker."
Content.hub.boss_locked_d9 = "The Silent Bell — silent until the three works are sealed"
Content.hub.boss_open_d9 = "The Silent Bell — the boss of Domain 9"
Content.hub.domain_locked_note_d9 = "The Clockmaker waits for Domains 3 and 6."
Content.hub.bell_button = "The Bell Tower"
Content.seal.boss_d9 = "The boss has fallen. Domain 9 is sealed."
Content.chronicle.d9l1 = "Domain 9 — Sorting the Mail. Sealed at the gate."
Content.chronicle.d9l2 = "Domain 9 — The Bell Must Ring. Sealed at the gate."
Content.chronicle.d9l3 = "Domain 9 — Errors With Names; Reading the Ashes. Sealed at the gate."
Content.chronicle.d9boss = "Domain 9 — The Silent Bell has fallen. The Clockmaker's Bell is kept."
Content.codex_nine = { spread = "The spread: nine leaves filled. Five leaves wait, blank." }
Content.codex_d9 = {
    title = "Domain 9 — the technique is yours",
    spread = "The spread: leaf IX is filled.",
    entry_title = "The bell must ring.",
    lines = {
        "Return expected failures. Raise broken invariants.",
        "Capture, check, and carry every protected call's cause.",
        "Keep error objects and trace evidence; render separately.",
        "A clean execution with unproven ground is no clean bill.",
        "In the Bell Tower your own harness diagnoses the road.",
    },
    loot_line = "Kept in the grimoire: The Clockmaker's Bell — the diagnostic harness.",
}
Content.completion_d9 = {
    title = "DOMAIN 9 — SEALED",
    lines = {
        "The Clockmaker unmuffles the tower's bell.",
        "Its voice reaches the road again. The guildhall",
        "gains a working tower, and your Bell takes its",
        "place beside the road's earlier gifts.",
        "",
        '"Silence is not evidence, Apprentice. When it',
        'breaks, let the bell say where, why, and how."',
    },
    to_title = "Return to the Title",
}
Content.bell = {
    title = "The Clockmaker's Bell Tower",
    closed_lines = {
        "The bell is muffled. Face the Silent Bell and keep",
        "its harness before the tower can diagnose the road.",
    },
    broken_lines = {
        "The kept inscription cannot ring. Repair your saved",
        "Bell at the practice bench; your knowledge remains.",
    },
    open_lines = {
        "Your own Bell keeps the tower. Choose a road inscription:",
        "a healthy lamp, a broken gear, or a keeper who eats errors.",
        "The report below comes from the harness you built.",
    },
    samples = {
        { name = "lamp", label = "The healthy lamp", source = "return true" },
        { name = "gear", label = "The broken gear", source = 'error({kind="invariant",site="gear",cause="broken"})' },
        { name = "keeper", label = "The muffled keeper", source = 'pcall(function() error("hidden") end) return true' },
    },
}

Content.hub.domain_tab_d10 = "D10"
Content.hub.board_note_d10 = "Domain 10 — Data & persistence, kept by the Registrar."
Content.hub.boss_locked_d10 = "The Dry Ledger — silent until the three works are sealed"
Content.hub.boss_open_d10 = "The Dry Ledger — the boss of Domain 10"
Content.hub.domain_locked_note_d10 = "The Registrar waits for the Clockmaker's seal."
Content.hub.store_button = "The Dry Store"
Content.seal.boss_d10 = "The boss has fallen. Domain 10 is sealed."
Content.chronicle.d10l1 = "Domain 10 — The Written Guest. Sealed at the gate."
Content.chronicle.d10l2 = "Domain 10 — The Sealed Pantry. Sealed at the gate."
Content.chronicle.d10l3 = "Domain 10 — The Dry Store. Sealed at the gate."
Content.chronicle.d10boss = "Domain 10 — The Dry Ledger has fallen. The Dry Ledger is kept."
Content.codex_ten = { spread = "The spread: ten leaves filled. Four leaves wait, blank." }
Content.codex_d10 = {
    title = "Domain 10 — the technique is yours",
    spread = "The spread: leaf X is filled.",
    entry_title = "Keep it dry.",
    lines = {
        "A table becomes text by a stated grammar, keys sorted.",
        "Input is believed only after the schema has walked it.",
        "Data as code loads fenced, in a room that holds nothing.",
        "Writes are staged and renamed; versions migrate one step.",
        "In the Dry Store your own Ledger keeps the road's books.",
    },
    loot_line = "Kept in the grimoire: The Dry Ledger — the persistence library.",
}
Content.completion_d10 = {
    title = "DOMAIN 10 — SEALED",
    lines = {
        "The Registrar closes the road's book and sets it",
        "on the dry shelf. Its pages have survived the rain,",
        "and your Ledger takes its place beside the road's",
        "earlier gifts.",
        "",
        '"A count is evidence, Apprentice. The believing',
        "is the schema's work, and the keeping is yours.\"",
    },
    to_title = "Return to the Title",
}
Content.store = {
    title = "The Registrar's Dry Store",
    closed_lines = {
        "The store's shelf is bare. Face The Dry Ledger and keep",
        "its library before the store can open the road's books.",
    },
    broken_lines = {
        "The kept inscription cannot keep. Repair your saved",
        "Ledger at the practice bench; your knowledge remains.",
    },
    open_lines = {
        "Your own Ledger keeps the store. Choose a book off",
        "the morning road: an old book, a current book, or a",
        "book from a year that has not come. The line below",
        "is what your Ledger makes of it: guest, days, toll.",
    },
    samples = {
        {
            label = "The old book",
            text = "DRYLEDGER\nm3:s5:guests3:Amas6:nightsi3;s7:versioni1;",
        },
        {
            label = "The current book",
            text = "DRYLEDGER\nm5:s4:daysi2;s4:paidTs4:tolli5;s5:guests4:Bryns7:versioni3;",
        },
        {
            label = "The future book",
            text = "DRYLEDGER\nm5:s4:daysi1;s4:paidFs4:tolli0;s5:guests2:Cys7:versioni9;",
        },
    },
}

-- Domain 11's surface: the Gardener's board, the eleventh
-- codex leaf, and the Night Garden — the station the
-- Gardener's Measure keeps, where three sample nights off
-- the road are run through the player's own Measure and the
-- line below is what it makes of them: sticks, turned away,
-- and the bound that fired, or "held".
Content.hub.domain_tab_d11 = "D11"
Content.hub.board_note_d11 = "Domain 11 — Garbage collection & performance, kept by the Gardener."
Content.hub.boss_locked_d11 = "The Feast That Eats the House — silent until the three works are sealed"
Content.hub.boss_open_d11 = "The Feast That Eats the House — the boss of Domain 11"
Content.hub.domain_locked_note_d11 = "Domain 11 waits on the tenth seal: The Dry Ledger has not fallen."
Content.hub.garden_button = "The Garden"
Content.seal.boss_d11 = "The boss has fallen. Domain 11 is sealed."
Content.chronicle.d11l1 = "Domain 11 — The Census of the Living. Sealed at the gate."
Content.chronicle.d11l2 = "Domain 11 — The Garden of Departing Guests. Sealed at the gate."
Content.chronicle.d11l3 = "Domain 11 — The Lean Kitchen. Sealed at the gate."
Content.chronicle.d11boss = "Domain 11 — The Feast That Eats the House has fallen. The Gardener's Measure is kept."
Content.codex_eleven = { spread = "The spread: eleven leaves filled. Three leaves wait, blank." }
Content.codex_d11 = {
    title = "Domain 11 — the technique is yours",
    spread = "The spread: leaf XI is filled.",
    entry_title = "Keep the garden.",
    lines = {
        "Reachability is life, and the census reads it off the panel.",
        "Weakness is a promise about who decides a departure.",
        "The finalizer is a smoke alarm, never the teardown.",
        "In a hot loop, garbage is a decision; the budget is evidence.",
        "In the Night Garden your own Measure runs the road's nights.",
    },
    loot_line = "Kept in the grimoire: The Gardener's Measure — the instrumentation and budget harness.",
}
Content.completion_d11 = {
    title = "DOMAIN 11 — SEALED",
    lines = {
        "The Gardener walks the hall at dawn and finds it",
        "standing: every guest accounted for, every departed",
        "guest departed, and the feast's leavings swept. Your",
        "Measure takes its place among the road's gifts.",
        "",
        '"Nothing here is kept by accident, Apprentice. That',
        'is the whole of the craft: the keeping is a decision."',
    },
    to_title = "Return to the Title",
}
Content.garden = {
    title = "The Gardener's Night Garden",
    closed_lines = {
        "The garden gate is shut. Face The Feast That Eats the",
        "House and keep its Measure before the garden can run",
        "the road's nights for you.",
    },
    broken_lines = {
        "The kept inscription cannot measure. Repair your saved",
        "Measure at the practice bench; your knowledge remains.",
    },
    open_lines = {
        "Your own Measure keeps the garden. Choose a night off",
        "the road: a calm night, a flood night, or a long night.",
        "The clerk runs it under the feast's bounds, and the",
        "line below is what your Measure makes of it: sticks,",
        "turned away, and the bound that fired — or held.",
    },
    samples = {
        { label = "The calm night", seed = 11, sticks = 600 },
        { label = "The flood night", seed = 29, sticks = 5000 },
        { label = "The long night", seed = 47, sticks = 3000 },
    },
}

-- ---------- Track 1 (Games): the Tablewright's Yard ----------

Content.hub.district_g1_button = "The Tablewright's Yard"
Content.hub.district_g1_open_note = "the district door stands open"
Content.hub.district_g1_closed_note = "the door opens when the nine bosses have fallen"

Content.district_g1 = {
    title = "The Tablewright's Yard",
    master_title = "The Tablewright",
    master_lines = {
        "The Tablewright deals to houses she will never",
        "visit, in weather she cannot command. Her law:",
        "a fixed step, a stated cap, guests with budgets,",
        "and no lying about the deal.",
    },
    board_note = "Track 1 — Games. Runtime: Track (Love, love-stub 1.0).",
    boss_locked = "The Table That Deals Itself — silent until the three works are sealed",
    boss_open = "The Table That Deals Itself — the boss of the Yard",
    engine_button = "The Engine",
    leaf_button = "The Leaf",
    hall_button = "The Hall",
}

Content.codex_g1 = {
    title = "Track 1 — the technique is yours",
    entry_title = "A hosted world is a state table, a clock law, and guests with budgets.",
    lines = {
        "The host calls you: load, update, draw. dt is weather;",
        "the fixed step is the law, and excess is dropped by name.",
        "Content is tables: load packs as data, never as trust,",
        "and refuse every fault by the field that failed.",
        "Guests are coroutines with manners: sixteen instructions",
        "to a step, and the seventeenth parks them by name.",
        "In the Yard your own Engine deals the matches.",
    },
    loot_line = "Kept in the grimoire: The Tablewright's Engine — the fixed-step hosted-game core.",
    blank_lines = {
        "The leaf is blank. The Tablewright's page fills when",
        "the Table That Deals Itself has fallen.",
    },
}

Content.completion_g1 = {
    title = "THE YARD — FIRST DISTRICT STANDING",
    lines = {
        "The Tablewright takes back her yard's last table,",
        "and it deals itself: pack, clock, and guests under",
        "one honest law, the record written as it runs.",
        "",
        '"A table that deals itself still answers to the',
        'hand that built it, Apprentice. Keep the hand honest."',
    },
    to_title = "Return to the Title",
}

local ENGINE_PACK_TRIO = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "tea" }, { wait = 200 }, { say = "more" } } },
        { name = "Wren", script = { { wait = 100 }, { say = "soup" } } },
        { name = "Cy", script = { { act = "waits" } } },
    },
}
]]

local ENGINE_PACK_STUBBORN = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "again" }, { loop = true } } },
        { name = "Wren", script = { { say = "soup" } } },
        { name = "Cy", script = { { wait = 100 }, { say = "late" } } },
    },
}
]]

local function engine_calm_frames(n)
    local frames = {}
    for i = 1, n do
        frames[i] = 16
    end
    return frames
end

Content.engine = {
    title = "The Tablewright's Engine",
    closed_lines = {
        "The Engine stands cold. Face the Table That Deals",
        "Itself and keep its core before the Yard can run on it.",
    },
    broken_lines = {
        "The kept inscription cannot deal. Repair your saved",
        "Engine at the practice bench; your knowledge remains.",
    },
    open_lines = {
        "Your own Engine keeps the Yard's tables. Choose a match:",
        "a morning deal, the same deal in a storm, or a table",
        "with a stubborn guest. The settle line below comes",
        "from the Engine you built.",
    },
    samples = {
        { name = "deal", label = "The morning deal", pack = ENGINE_PACK_TRIO, frames = engine_calm_frames(25) },
        {
            name = "storm",
            label = "The storm table",
            pack = ENGINE_PACK_TRIO,
            frames = { 0, 16, 16, 250, 16, 33, 8, 100, 16, 16, 500, 16, 16, 16, 16, 250, 16, 16, 16, 16 },
        },
        {
            name = "stubborn",
            label = "The stubborn guest",
            pack = ENGINE_PACK_STUBBORN,
            frames = engine_calm_frames(25),
        },
    },
    back = "Return to the Yard",
}

Content.chronicle.g1l1 = "In the Yard, the dealt table learned a clock law the weather cannot bend."
Content.chronicle.g1l2 = "The set table judged its first pack, field by field, and refused by name."
Content.chronicle.g1l3 = "The patient guests took their seats; the stubborn one was parked by name."
Content.chronicle.g1boss = "The Table That Deals Itself fell. The Yard runs on the Apprentice's Engine."
return Content
