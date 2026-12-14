// Pure Niri event reducer. Keep immutable snapshots for QML bindings.
function applyWorkspaces(previous, event) {
    if (event.WorkspacesChanged)
        return event.WorkspacesChanged.workspaces || [];
    if (event.WorkspaceActivated) {
        const change = event.WorkspaceActivated;
        const target = previous.find(w => w.id === change.id);
        if (!target)
            return previous;
        return previous.map(w => Object.assign({}, w, {
            is_active: w.output === target.output ? w.id === target.id : w.is_active,
            is_focused: change.focused ? w.id === target.id : w.is_focused
        }));
    }
    if (event.WorkspaceUrgencyChanged) {
        const change = event.WorkspaceUrgencyChanged;
        return previous.map(w => w.id === change.id
            ? Object.assign({}, w, {is_urgent: change.urgent}) : w);
    }
    if (event.WorkspaceActiveWindowChanged) {
        const change = event.WorkspaceActiveWindowChanged;
        return previous.map(w => w.id === change.workspace_id
            ? Object.assign({}, w, {active_window_id: change.active_window_id}) : w);
    }
    return previous;
}

function forOutput(workspaces, output) {
    return workspaces.filter(w => w.output === output).sort((a, b) => a.idx - b.idx);
}
