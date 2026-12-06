pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import qs.core
import Quickshell.Services.Mpris

// The MPRIS player the island follows: a playing one first, preferring
// config modules.media.preferredPlayers in order, then the first player.
Singleton {
    id: root

    readonly property list<MprisPlayer> players: Mpris.players.values
    readonly property MprisPlayer player: pick(players, Config.modules.media.preferredPlayers)
    readonly property bool playing: player?.isPlaying ?? false

    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""
    // Seconds.
    readonly property real position: player?.position ?? 0
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real progress: length > 0 ? Math.min(1, position / length) : 0

    // Lower is better; players not in the list rank after all that are.
    function preference(player: MprisPlayer, preferred: list<string>): int {
        const names = [player.identity, player.desktopEntry, player.dbusName].map(n => (n ?? "").toLowerCase());
        const index = preferred.findIndex(p => names.some(n => n.includes(p.toLowerCase())));
        return index === -1 ? preferred.length : index;
    }

    function pick(players: list<MprisPlayer>, preferred: list<string>): MprisPlayer {
        let best = null;
        for (const p of players) {
            if (!best)
                best = p;
            else if (p.isPlaying !== best.isPlaying) {
                if (p.isPlaying)
                    best = p;
            } else if (root.preference(p, preferred) < root.preference(best, preferred))
                best = p;
        }
        return best;
    }

    function togglePlaying(): void {
        if (root.player?.canTogglePlaying)
            root.player.togglePlaying();
    }

    function next(): void {
        if (root.player?.canGoNext)
            root.player.next();
    }

    function previous(): void {
        if (root.player?.canGoPrevious)
            root.player.previous();
    }

    // Seek by `seconds` (negative goes back).
    function seekBy(seconds: real): void {
        if (root.player?.canSeek)
            root.player.seek(seconds);
    }

    // "m:ss", or "h:mm:ss" from one hour.
    function formatTime(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor(total / 60) % 60;
        const s = String(total % 60).padStart(2, "0");
        return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${s}` : `${m}:${s}`;
    }

    // MPRIS doesn't signal position changes; ask once a second while playing.
    Timer {
        interval: 1000
        repeat: true
        running: root.playing && (root.player?.positionSupported ?? false)
        onTriggered: root.player.positionChanged()
    }
}
