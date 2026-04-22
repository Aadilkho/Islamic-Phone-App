// Shell.jsx — top bar, bottom nav, phone canvas. All screens mount into this.

const SakinaTopBar = ({ title, onBack, trailing }) => (
  <div style={{
    display: 'flex', alignItems: 'center', justifyContent: 'space-between',
    height: 52, padding: '0 16px', borderBottom: '1px solid rgba(164,141,120,0.14)',
    background: 'var(--bg)', position: 'relative',
  }}>
    <div style={{ width: 40 }}>
      {onBack && (
        <button onClick={onBack} style={{
          background: 'transparent', border: 0, padding: 8, margin: -8, cursor: 'pointer',
          color: 'var(--fg-1)', display: 'flex',
        }}>
          <i className="ph ph-arrow-left" style={{ fontSize: 22 }} />
        </button>
      )}
    </div>
    <div style={{
      fontFamily: 'var(--font-display)', fontSize: 18, color: 'var(--fg-1)',
      letterSpacing: '-0.01em', fontVariationSettings: '"opsz" 24',
    }}>{title}</div>
    <div style={{ width: 40, display: 'flex', justifyContent: 'flex-end', color: 'var(--fg-2)' }}>
      {trailing}
    </div>
  </div>
);

const SakinaBottomNav = ({ active, onNav }) => {
  const tabs = [
    { id: 'home',    icon: 'ph-house-simple', label: 'Home' },
    { id: 'qiblah',  icon: 'ph-compass',      label: 'Qiblah' },
    { id: 'tasbih',  icon: 'ph-circles-three',label: 'Tasbih' },
    { id: 'quran',   icon: 'ph-book-open',    label: 'Quran' },
    { id: 'habits',  icon: 'ph-chart-bar',    label: 'Habits' },
  ];
  return (
    <div style={{
      position: 'absolute', bottom: 0, left: 0, right: 0,
      padding: '8px 12px 22px',
      background: 'rgba(250,249,246,0.82)',
      backdropFilter: 'saturate(140%) blur(20px)',
      WebkitBackdropFilter: 'saturate(140%) blur(20px)',
      borderTop: '1px solid rgba(164,141,120,0.14)',
      display: 'flex', justifyContent: 'space-around',
    }}>
      {tabs.map(t => {
        const isActive = t.id === active;
        return (
          <button key={t.id} onClick={() => onNav(t.id)} style={{
            background: 'transparent', border: 0, cursor: 'pointer',
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 3,
            color: isActive ? 'var(--fg-1)' : 'var(--fg-3)',
            padding: '6px 10px', transition: 'color 150ms cubic-bezier(.22,.61,.36,1)',
          }}>
            <i className={`ph ${t.icon}`} style={{ fontSize: 24 }} />
            <span style={{ fontSize: 10, fontWeight: isActive ? 500 : 400, letterSpacing: 0.02 }}>
              {t.label}
            </span>
          </button>
        );
      })}
    </div>
  );
};

// Phone canvas — a soft bezel, content area, with paint-it-yourself top/bottom.
const PhoneShell = ({ children, background }) => (
  <div style={{
    width: 390, height: 780, borderRadius: 44, overflow: 'hidden',
    position: 'relative', background: background || 'var(--bg)',
    boxShadow: '0 40px 80px rgba(43,36,32,0.18), 0 0 0 1px rgba(43,36,32,0.10)',
    fontFamily: 'var(--font-ui)',
  }}>
    {/* tiny status bar — just the time, keeping things calm */}
    <div style={{
      position: 'absolute', top: 0, left: 0, right: 0, height: 44,
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      padding: '14px 28px 0', fontSize: 13, fontWeight: 600, color: 'var(--fg-1)', zIndex: 5,
    }}>
      <span style={{ fontVariantNumeric: 'tabular-nums' }}>6:00</span>
      <span style={{ display: 'flex', gap: 5, alignItems: 'center', color: 'var(--fg-2)' }}>
        <i className="ph ph-cell-signal-high" style={{ fontSize: 14 }}/>
        <i className="ph ph-wifi-high" style={{ fontSize: 14 }}/>
        <i className="ph ph-battery-high" style={{ fontSize: 16 }}/>
      </span>
    </div>
    <div style={{ position: 'absolute', top: 44, left: 0, right: 0, bottom: 0, overflow: 'hidden' }}>
      {children}
    </div>
  </div>
);

Object.assign(window, { SakinaTopBar, SakinaBottomNav, PhoneShell });
