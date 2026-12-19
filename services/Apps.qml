pragma Singleton
import QtQuick
import Quickshell

// Installed applications (desktop entries) and the launcher's search.
Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values
        .filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    // Finds the desktop entry for a Wayland app id / window class.
    function entryFor(appId) {
        if (!appId) return null;
        const direct = DesktopEntries.byId(appId) ?? DesktopEntries.byId(appId.toLowerCase());
        if (direct) return direct;
        if (DesktopEntries.heuristicLookup) return DesktopEntries.heuristicLookup(appId);
        const lower = appId.toLowerCase();
        return all.find(a => (a.startupClass ?? "").toLowerCase() === lower
            || a.id.toLowerCase().endsWith("." + lower)) ?? null;
    }

    function nameFor(appId) {
        return entryFor(appId)?.name ?? appId ?? "";
    }

    function iconFor(appId) {
        const e = entryFor(appId);
        return Quickshell.iconPath(e?.icon || appId?.toLowerCase() || "", "application-x-executable");
    }

    // Lower is better; -1 means no match.
    function _score(text, q) {
        if (!text) return -1;
        const t = text.toLowerCase();
        if (t === q) return 0;
        if (t.startsWith(q)) return 1;
        if (t.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 2;
        if (t.includes(q)) return 3;
        // in-order subsequence ("vsc" -> "Visual Studio Code")
        let i = 0;
        for (const c of t) if (c === q[i]) i++;
        return i === q.length ? 5 : -1;
    }

    function search(query) {
        const q = query.trim().toLowerCase();
        if (q.length === 0) return [];
        const scored = [];
        for (const a of all) {
            const fields = [
                [a.name, 0], [a.genericName, 1], [a.id, 2],
                [(a.keywords ?? []).join(" "), 2], [a.comment, 4]
            ];
            let best = -1;
            for (const [text, penalty] of fields) {
                const s = _score(text, q);
                if (s >= 0 && (best < 0 || s + penalty < best)) best = s + penalty;
            }
            if (best >= 0) scored.push({ app: a, score: best });
        }
        scored.sort((x, y) => x.score - y.score || x.app.name.localeCompare(y.app.name));
        return scored.slice(0, 40).map(s => s.app);
    }

    function launch(entry) {
        if (entry) entry.execute();
    }
}
