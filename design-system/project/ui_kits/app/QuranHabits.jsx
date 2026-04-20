// QuranHabits.jsx — Quran reader + Habit dashboard

const QuranScreen = () => {
  const [translate, setTranslate] = React.useState(true);
  const [sepia, setSepia] = React.useState(false);
  const ayahs = [
    { n: 255, ar: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
      tr: 'Allāh — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep.' },
    { n: 256, ar: 'لَا إِكْرَاهَ فِي الدِّينِ ۖ قَدْ تَبَيَّنَ الرُّشْدُ مِنَ الْغَيِّ',
      tr: 'There shall be no compulsion in religion. The right course has become clear from the wrong.' },
  ];
  const bg = sepia ? 'var(--bg-quran)' : 'var(--bg)';
  return (
    <div style={{ height: '100%', display: 'flex', flexDirection: 'column', background: bg }}>
      <div style={{ padding: '18px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <i className="ph ph-arrow-left" style={{ fontSize: 22, color: 'var(--fg-1)' }}/>
        <div style={{ textAlign: 'center' }}>
          <div style={{ fontFamily: 'var(--font-display)', fontSize: 16, color: 'var(--fg-1)', fontVariationSettings: '"opsz" 24' }}>Al-Baqarah</div>
          <div style={{ fontSize: 11, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums' }}>juz 3 · 255–256</div>
        </div>
        <i className="ph ph-bookmark-simple" style={{ fontSize: 20, color: 'var(--fg-2)' }}/>
      </div>
      <div style={{ flex: 1, overflowY: 'auto', padding: '10px 24px 120px' }}>
        {ayahs.map(a => (
          <div key={a.n} style={{ marginBottom: 28 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 14 }}>
              <EightPointStar size={18} color="var(--saffron)" filled={false} />
              <div style={{ fontSize: 11, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums', letterSpacing: 0.04 }}>
                āyah {a.n}
              </div>
              <div style={{ flex: 1, height: 1, background: 'var(--divider)' }}/>
            </div>
            <div style={{
              fontFamily: 'var(--font-arabic)', direction: 'rtl', fontSize: 24,
              color: 'var(--fg-1)', lineHeight: 2.0, textAlign: 'right',
            }}>{a.ar}</div>
            {translate && (
              <div style={{
                marginTop: 12, fontSize: 15, color: 'var(--fg-2)',
                lineHeight: 1.6, fontStyle: 'italic', textWrap: 'pretty',
              }}>{a.tr}</div>
            )}
          </div>
        ))}
      </div>
      <div style={{
        position: 'absolute', bottom: 80, left: 20, right: 20,
        background: sepia ? '#E6D9BC' : 'var(--bg-raised)',
        border: '1px solid var(--divider)', borderRadius: 14,
        padding: '10px 14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center',
      }}>
        <button onClick={() => setTranslate(t => !t)} style={{
          background: 'transparent', border: 0, cursor: 'pointer',
          display: 'flex', alignItems: 'center', gap: 6, color: 'var(--fg-2)', fontSize: 13,
        }}>
          <i className={`ph ph-translate`} style={{ fontSize: 18 }}/>
          {translate ? 'Hide' : 'Show'} translation
        </button>
        <button onClick={() => setSepia(s => !s)} style={{
          background: 'transparent', border: 0, cursor: 'pointer',
          display: 'flex', alignItems: 'center', gap: 6, color: 'var(--fg-2)', fontSize: 13,
        }}>
          <i className="ph ph-sun-dim" style={{ fontSize: 18 }}/>
          {sepia ? 'Cream' : 'Parchment'}
        </button>
      </div>
    </div>
  );
};

// Habits — quiet metrics, 8-week dot grid, reminders
const HabitMetric = ({ label, value, unit }) => (
  <div style={{ flex: 1, minWidth: 0, background: 'var(--bg-raised)', borderRadius: 14, padding: 14, boxShadow: 'var(--shadow-whisper)' }}>
    <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04 }}>{label}</div>
    <div style={{
      fontFamily: 'var(--font-display)', fontSize: 28, color: 'var(--fg-1)',
      fontVariationSettings: '"opsz" 96', letterSpacing: '-0.018em',
      fontVariantNumeric: 'tabular-nums', lineHeight: 1.1, marginTop: 6,
    }}>{value}</div>
    <div style={{ fontSize: 11, color: 'var(--fg-3)', marginTop: 2 }}>{unit}</div>
  </div>
);

const DotGrid = () => {
  // 8 weeks × 7 days of opacity — no fire, no streak language
  const pattern = [
    [0,1,1,0,1,1,1], [1,1,1,1,1,0,1], [1,0,1,1,1,1,1], [1,1,1,1,1,1,1],
    [0,1,1,1,0,1,1], [1,1,1,1,1,1,1], [1,1,0,1,1,1,1], [1,1,1,1,1,1,0],
  ];
  return (
    <div style={{ background: 'var(--bg-raised)', borderRadius: 14, padding: 18, boxShadow: 'var(--shadow-whisper)' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 10 }}>
        <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04 }}>fajr on time · 8 weeks</div>
        <div style={{ fontSize: 11, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums' }}>47 / 56</div>
      </div>
      <div style={{ display: 'flex', gap: 6 }}>
        {pattern.map((week, i) => (
          <div key={i} style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            {week.map((v, j) => (
              <div key={j} style={{
                width: 14, height: 14, borderRadius: 3,
                background: v ? 'var(--accent)' : 'var(--creamed-oat)',
                opacity: v ? 0.85 : 1,
              }}/>
            ))}
          </div>
        ))}
      </div>
    </div>
  );
};

const ReminderRow = ({ title, time, on }) => (
  <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '14px 4px', borderBottom: '1px solid var(--divider)' }}>
    <i className="ph ph-bell" style={{ fontSize: 20, color: 'var(--fg-2)' }}/>
    <div style={{ flex: 1 }}>
      <div style={{ fontSize: 14, color: 'var(--fg-1)' }}>{title}</div>
      <div style={{ fontSize: 12, color: 'var(--fg-3)', fontVariantNumeric: 'tabular-nums' }}>{time}</div>
    </div>
    <div style={{
      width: 40, height: 22, background: on ? 'var(--accent)' : 'var(--creamed-oat)',
      borderRadius: 999, position: 'relative', transition: 'background 150ms',
    }}>
      <div style={{
        position: 'absolute', top: 2, left: on ? 20 : 2, width: 18, height: 18,
        background: 'var(--bg)', borderRadius: 999, boxShadow: '0 1px 2px rgba(43,36,32,0.14)',
        transition: 'left 150ms cubic-bezier(.22,.61,.36,1)',
      }}/>
    </div>
  </div>
);

const HabitsScreen = () => (
  <div style={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
    <div style={{ padding: '18px 20px 8px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
      <div>
        <div style={{ fontSize: 12, color: 'var(--fg-3)' }}>this month</div>
        <div style={{
          fontFamily: 'var(--font-display)', fontSize: 26, color: 'var(--fg-1)',
          fontVariationSettings: '"opsz" 48', letterSpacing: '-0.015em',
        }}>Shawwāl</div>
      </div>
      <i className="ph ph-gear" style={{ fontSize: 22, color: 'var(--fg-2)' }}/>
    </div>
    <div style={{ flex: 1, overflowY: 'auto', padding: '8px 20px 100px', display: 'flex', flexDirection: 'column', gap: 14 }}>
      <div style={{ display: 'flex', gap: 10 }}>
        <HabitMetric label="tasbīḥ" value="1,284" unit="counts" />
        <HabitMetric label="mosque" value="9" unit="visits" />
        <HabitMetric label="Quran" value="42" unit="pages" />
      </div>
      <DotGrid />
      <div style={{ background: 'var(--bg-raised)', borderRadius: 14, padding: '4px 18px', boxShadow: 'var(--shadow-whisper)' }}>
        <div style={{ fontSize: 11, color: 'var(--fg-3)', letterSpacing: 0.04, padding: '14px 0 4px' }}>reminders</div>
        <ReminderRow title="Fajr azan" time="4:52" on={true}/>
        <ReminderRow title="Quran — 2 pages" time="after Maghrib" on={true}/>
        <ReminderRow title="Evening dhikr" time="after ʿAṣr" on={false}/>
      </div>
    </div>
  </div>
);

Object.assign(window, { QuranScreen, HabitsScreen });
