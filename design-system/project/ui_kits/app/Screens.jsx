// Screens.jsx — all screen bodies in one module for compactness.

// ───────── SPLASH ─────────
const SplashScreen = ({ onEnter }) => (
  <div onClick={onEnter} style={{
    height: '100%', background: 'var(--bg)', position: 'relative',
    display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    cursor: 'pointer', padding: 40, boxSizing: 'border-box',
  }}>
    <div style={{ position: 'absolute', inset: 0, padding: 40, color: 'var(--desert-rock)', opacity: 0.9 }}>
      <StarGridMotif opacity={0.22} />
    </div>
    <div style={{ position: 'relative', textAlign: 'center' }}>
      <div style={{
        fontFamily: 'var(--font-arabic)', direction: 'rtl',
        fontSize: 30, color: 'var(--fg-1)', lineHeight: 1.8, marginBottom: 80,
      }}>
        بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
      </div>
      <div style={{
        fontFamily: 'var(--font-display)', fontSize: 56, color: 'var(--fg-1)',
        fontVariationSettings: '"opsz" 144', letterSpacing: '-0.02em', lineHeight: 1,
      }}>Sakīna</div>
      <div style={{ marginTop: 10, color: 'var(--fg-3)', fontSize: 13, letterSpacing: 0.04 }}>
        a settling of the heart
      </div>
    </div>
    <div style={{ position: 'absolute', bottom: 48, color: 'var(--fg-3)', fontSize: 12, opacity: 0.7 }}>
      tap to begin
    </div>
  </div>
);

// ───────── HOME ─────────
const PrayerCard = () => (
  <div style={{
    background: 'var(--bg-raised)', borderRadius: 14, padding: '22px 24px',
    boxShadow: 'var(--shadow-whisper)',
    display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end',
  }}>
    <div>
      <div style={{
        display: 'inline-flex', alignItems: 'center', gap: 6,
        padding: '3px 10px', background: 'var(--accent)', color: '#F0E8DC',
        borderRadius: 999, fontSize: 11, fontWeight: 500, letterSpacing: 0.02,
      }}>
        <span style={{ width: 5, height: 5, background: '#F0E8DC', borderRadius: 999 }}/>
        now
      </div>
      <div style={{
        fontFamily: 'var(--font-display)', fontSize: 32, color: 'var(--fg-1)',
        fontVariationSettings: '"opsz" 96', letterSpacing: '-0.018em', marginTop: 6,
      }}>Maghrib</div>
      <div style={{ fontSize: 12, color: 'var(--fg-3)', marginTop: 2 }}>Hyderabad</div>
    </div>
    <div style={{ textAlign: 'right' }}>
      <div style={{
        fontFamily: 'var(--font-display)', fontSize: 44, color: 'var(--fg-1)',
        fontVariationSettings: '"opsz" 144', letterSpacing: '-0.02em', lineHeight: 1,
        fontVariantNumeric: 'tabular-nums',
      }}>6:42</div>
      <div style={{ fontSize: 12, color: 'var(--fg-3)', marginTop: 4 }}>in 42 minutes</div>
    </div>
  </div>
);

const DuaCard = () => (
  <div style={{ background: 'var(--bg-raised)', borderRadius: 14, padding: 22, boxShadow: 'var(--shadow-whisper)' }}>
    <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04, marginBottom: 10 }}>duʿāʾ of the day</div>
    <div style={{ fontFamily: 'var(--font-arabic)', direction: 'rtl', fontSize: 22, color: 'var(--fg-1)', lineHeight: 1.9 }}>
      رَبِّ زِدْنِي عِلْمًا
    </div>
    <div style={{ marginTop: 8, fontSize: 14, color: 'var(--fg-2)', fontStyle: 'italic', lineHeight: 1.5 }}>
      My Lord, increase me in knowledge.
    </div>
    <div style={{ marginTop: 10, fontSize: 11, color: 'var(--fg-3)', fontFamily: 'ui-monospace, Menlo, monospace' }}>
      Ṭā Hā · 20 : 114
    </div>
  </div>
);

const TasbihQuick = ({ onOpen }) => (
  <button onClick={onOpen} style={{
    position: 'relative', background: 'var(--bg-raised)', border: 0,
    borderRadius: 22, padding: '20px 22px', width: '100%', cursor: 'pointer',
    display: 'flex', alignItems: 'center', justifyContent: 'space-between',
    boxShadow: 'var(--shadow-whisper)', overflow: 'hidden',
    transition: 'transform 120ms cubic-bezier(.22,.61,.36,1)',
  }}
  onMouseDown={e => e.currentTarget.style.transform = 'scale(0.98)'}
  onMouseUp={e => e.currentTarget.style.transform = 'scale(1)'}
  onMouseLeave={e => e.currentTarget.style.transform = 'scale(1)'}
  >
    <div style={{ position: 'absolute', right: -30, top: -20, width: 160, height: 160, color: 'var(--desert-rock)' }}>
      <StarGridMotif opacity={0.22} />
    </div>
    <div style={{ position: 'relative', textAlign: 'left' }}>
      <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04 }}>tap to count</div>
      <div style={{
        fontFamily: 'var(--font-display)', fontSize: 28, color: 'var(--fg-1)',
        fontVariationSettings: '"opsz" 48', letterSpacing: '-0.015em', marginTop: 2,
      }}>Subḥān Allāh</div>
    </div>
    <div style={{
      position: 'relative', fontFamily: 'var(--font-display)', fontSize: 48,
      color: 'var(--fg-1)', fontVariationSettings: '"opsz" 144',
      letterSpacing: '-0.04em', fontVariantNumeric: 'tabular-nums', lineHeight: 1,
    }}>12</div>
  </button>
);

const BookmarkCard = () => (
  <div style={{ background: 'var(--bg-raised)', borderRadius: 14, padding: 22, boxShadow: 'var(--shadow-whisper)' }}>
    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
      <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04 }}>last read</div>
      <div style={{ fontSize: 12, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums' }}>2 : 255</div>
    </div>
    <div style={{
      fontFamily: 'var(--font-display)', fontSize: 22, color: 'var(--fg-1)',
      letterSpacing: '-0.015em', marginTop: 6, fontVariationSettings: '"opsz" 48',
    }}>Āyat al-Kursī</div>
    <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginTop: 12 }}>
      <div style={{ flex: 1, height: 3, background: 'var(--creamed-oat)', borderRadius: 2, overflow: 'hidden' }}>
        <div style={{ width: '38%', height: '100%', background: 'var(--accent)' }}/>
      </div>
      <div style={{ fontSize: 11, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums' }}>juz 3</div>
    </div>
  </div>
);

const HomeScreen = ({ goto }) => (
  <div style={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
    <div style={{
      padding: '18px 20px 10px', display: 'flex',
      justifyContent: 'space-between', alignItems: 'center',
    }}>
      <div>
        <div style={{ fontSize: 12, color: 'var(--fg-3)' }}>As-salāmu ʿalaykum</div>
        <div style={{
          fontFamily: 'var(--font-display)', fontSize: 26, color: 'var(--fg-1)',
          fontVariationSettings: '"opsz" 48', letterSpacing: '-0.015em',
        }}>Thursday, 9 Shawwāl</div>
      </div>
      <i className="ph ph-list" style={{ fontSize: 22, color: 'var(--fg-1)' }}/>
    </div>
    <div style={{ padding: '0 20px', display: 'flex', flexDirection: 'column', gap: 14, flex: 1, overflowY: 'auto', paddingBottom: 100 }}>
      <PrayerCard />
      <DuaCard />
      <TasbihQuick onOpen={() => goto('tasbih')} />
      <BookmarkCard />
    </div>
  </div>
);

Object.assign(window, { SplashScreen, HomeScreen, PrayerCard, DuaCard, TasbihQuick, BookmarkCard });
