// TasbihScreen.jsx — giant counter, dhikr name, reset, geometric motif behind.

const TasbihScreen = () => {
  const [count, setCount] = React.useState(33);
  const [tick, setTick] = React.useState(false);
  const [dhikr, setDhikr] = React.useState(0);
  const dhikrs = [
    { ar: 'سُبْحَانَ ٱللَّٰه', tr: 'Subḥān Allāh', target: 33 },
    { ar: 'ٱلْحَمْدُ لِلَّٰه', tr: 'Alḥamdulillāh', target: 33 },
    { ar: 'ٱللَّٰهُ أَكْبَر', tr: 'Allāhu akbar', target: 34 },
  ];
  const current = dhikrs[dhikr];

  const handle = () => {
    setCount(c => c + 1);
    setTick(true);
    setTimeout(() => setTick(false), 240);
  };

  return (
    <div style={{ height: '100%', display: 'flex', flexDirection: 'column', background: 'var(--bg)' }}>
      <div style={{ padding: '18px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <i className="ph ph-arrow-left" style={{ fontSize: 22, color: 'var(--fg-1)' }}/>
        <div style={{ fontFamily: 'var(--font-display)', fontSize: 16, color: 'var(--fg-1)', fontVariationSettings: '"opsz" 24' }}>Tasbīḥ</div>
        <i className="ph ph-gear" style={{ fontSize: 20, color: 'var(--fg-2)' }}/>
      </div>
      <div style={{ display: 'flex', justifyContent: 'center', gap: 6, marginTop: 8, marginBottom: 14 }}>
        {dhikrs.map((d, i) => (
          <button key={i} onClick={() => { setDhikr(i); setCount(0); }}
            style={{
              padding: '5px 12px', border: 0, borderRadius: 8, cursor: 'pointer',
              fontFamily: 'var(--font-ui)', fontSize: 12,
              background: i === dhikr ? 'var(--midnight-clay)' : 'var(--bg-raised)',
              color: i === dhikr ? '#F0E8DC' : 'var(--fg-2)',
            }}>{d.tr}</button>
        ))}
      </div>
      <button onClick={handle} style={{
        flex: 1, position: 'relative', background: 'transparent', border: 0, cursor: 'pointer',
        display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
        padding: 0, margin: '0 20px 100px', borderRadius: 22,
      }}>
        <div style={{ position: 'absolute', inset: 0, color: 'var(--desert-rock)' }}>
          <StarGridMotif opacity={0.18} />
        </div>
        <div style={{
          fontFamily: 'var(--font-arabic-display)', direction: 'rtl',
          fontSize: 28, color: 'var(--fg-2)', position: 'relative', marginBottom: 8,
        }}>{current.ar}</div>
        <div style={{
          fontFamily: 'var(--font-display)', fontSize: 128,
          color: 'var(--fg-1)', fontVariationSettings: '"opsz" 144',
          letterSpacing: '-0.04em', fontVariantNumeric: 'tabular-nums',
          lineHeight: 1, position: 'relative',
          transform: tick ? 'scale(1.06)' : 'scale(1)',
          transition: 'transform 240ms cubic-bezier(.22,.61,.36,1)',
        }}>{count}</div>
        <div style={{ marginTop: 12, fontSize: 12, color: 'var(--fg-3)', position: 'relative', fontVariantNumeric: 'tabular-nums' }}>
          {count} of {current.target}
        </div>
      </button>
      <div style={{ position: 'absolute', bottom: 92, left: 0, right: 0, display: 'flex', justifyContent: 'center', gap: 12 }}>
        <button onClick={(e) => { e.stopPropagation(); setCount(0); }} className="btn btn-secondary" style={{ fontSize: 13, padding: '10px 18px' }}>
          Hold to reset
        </button>
      </div>
    </div>
  );
};

// QiblahScreen — compass, bearing arrow pointing to Kaaba
const QiblahScreen = () => {
  const bearing = 254; // degrees from north (fake)
  return (
    <div style={{ height: '100%', display: 'flex', flexDirection: 'column', background: 'var(--bg)' }}>
      <div style={{ padding: '18px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <i className="ph ph-arrow-left" style={{ fontSize: 22, color: 'var(--fg-1)' }}/>
        <div style={{ fontFamily: 'var(--font-display)', fontSize: 16, color: 'var(--fg-1)', fontVariationSettings: '"opsz" 24' }}>Qiblah</div>
        <i className="ph ph-info" style={{ fontSize: 20, color: 'var(--fg-2)' }}/>
      </div>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', paddingBottom: 110, paddingTop: 8 }}>
        <div style={{ position: 'relative', width: 240, height: 240 }}>
          <svg viewBox="-150 -150 300 300" style={{ width: '100%', height: '100%' }}>
            <circle cx="0" cy="0" r="140" fill="var(--bg-raised)" stroke="var(--divider)" strokeWidth="1"/>
            <circle cx="0" cy="0" r="110" fill="none" stroke="var(--divider)" strokeWidth="0.5"/>
            {/* tick marks */}
            {Array.from({ length: 72 }).map((_, i) => {
              const a = (i * 5 * Math.PI) / 180;
              const major = i % 18 === 0;
              const r1 = 140;
              const r2 = major ? 124 : 132;
              return <line key={i}
                x1={Math.sin(a)*r1} y1={-Math.cos(a)*r1}
                x2={Math.sin(a)*r2} y2={-Math.cos(a)*r2}
                stroke={major ? 'var(--fg-1)' : 'var(--fg-3)'} strokeWidth={major ? 1.5 : 0.6}/>;
            })}
            {/* cardinals */}
            {['N','E','S','W'].map((l, i) => {
              const a = i * 90 * Math.PI / 180;
              const r = 100;
              return <text key={l}
                x={Math.sin(a)*r} y={-Math.cos(a)*r + 5}
                textAnchor="middle"
                fontFamily="var(--font-display)" fontSize="16"
                fill={l === 'N' ? 'var(--accent)' : 'var(--fg-3)'}>{l}</text>;
            })}
            {/* bearing line — to Kaaba */}
            <g transform={`rotate(${bearing})`}>
              <line x1="0" y1="0" x2="0" y2="-130" stroke="var(--saffron)" strokeWidth="1.5"/>
              <g transform="translate(0,-130)">
                <circle r="18" fill="var(--bg)" stroke="var(--saffron)" strokeWidth="1"/>
                <g transform="translate(-12,-12)" stroke="var(--midnight-clay)" strokeWidth="1" fill="none" strokeLinejoin="round">
                  <rect x="4" y="8" width="16" height="12"/>
                  <path d="M4,8 L8,4 L24,4 L20,8"/>
                  <path d="M20,8 L24,4 L24,16 L20,20"/>
                </g>
              </g>
            </g>
            {/* center */}
            <circle r="4" fill="var(--fg-1)"/>
          </svg>
        </div>
        <div style={{
          marginTop: 20, fontFamily: 'var(--font-display)', fontSize: 56,
          color: 'var(--fg-1)', fontVariationSettings: '"opsz" 144',
          letterSpacing: '-0.02em', lineHeight: 1, fontVariantNumeric: 'tabular-nums',
        }}>254°</div>
        <div style={{ marginTop: 6, fontSize: 13, color: 'var(--fg-3)' }}>
          Mecca · 6,842 km
        </div>
      </div>
    </div>
  );
};

Object.assign(window, { TasbihScreen, QiblahScreen });
