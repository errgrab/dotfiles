// Small, deterministic fuzzy matcher: exact > prefix > substring > subsequence.
function score(text, query) {
    text = (text || "").toLowerCase();
    if (text === query) return 1000;
    if (text.startsWith(query)) return 800 - Math.min(text.length, 100);
    const at = text.indexOf(query);
    if (at >= 0) return 600 - Math.min(at, 100);
    let pos = 0, first = -1, last = -1;
    for (let i = 0; i < text.length && pos < query.length; ++i) {
        if (text[i] === query[pos]) {
            if (first < 0) first = i;
            last = i;
            ++pos;
        }
    }
    return pos === query.length ? 300 - Math.min(last - first + first, 200) : -1;
}

function search(entries, query) {
    const words = query.toLowerCase().trim().split(/\s+/).filter(Boolean);
    return Array.from(entries).map(entry => {
        const fields = [entry.name, entry.id, entry.genericName,
                        Array.from(entry.keywords || []).join(" ")];
        let rank = 0;
        for (const word of words) {
            const best = Math.max(...fields.map((field, i) => {
                const value = score(field, word);
                return value < 0 ? -1 : value - i * 60;
            }));
            if (best < 0) return null;
            rank += best;
        }
        return {entry, rank};
    }).filter(Boolean).sort((a, b) => b.rank - a.rank ||
        a.entry.name.localeCompare(b.entry.name)).map(result => result.entry);
}
