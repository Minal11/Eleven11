type SessionLink = {
  sessionId: string;
  index?: number;
};

type Listener = (link: SessionLink) => void;

let pending: SessionLink | null = null;
const listeners = new Set<Listener>();

export function setPendingSession(sessionId: string, index?: number): void {
  pending = {sessionId, index};
  listeners.forEach(listener => listener(pending as SessionLink));
}

export function consumePendingSession(): SessionLink | null {
  const value = pending;
  pending = null;
  return value;
}

export function subscribePendingSession(listener: Listener): () => void {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}
