// Motifs.jsx — inline motif SVGs reused across screens.
// Redesigned against inspo5.jpg (jali mashrabiya) and historical girih
// references: 8-point star grid (zellige), arabesque corner (islimi rumi
// vine with split-leaf palmettes), strap-weave rule. All stroke-only, no
// cartoon flourishes, no solid floral shapes.

const StarGridMotif = ({ opacity = 0.35, color = 'var(--desert-rock)' }) => (
  <svg viewBox="0 0 220 220" fill="none" stroke={color} strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" style={{ width: '100%', height: '100%', opacity, color }}>
    {/* 8-point girih lattice: 5 stars (4 corners + centre), 4 kite-4 stars on
        mid-edges, irregular hex strap cells tying the weave together. */}
    <defs>
      <g id="s8g">
        <path d="M0,-40 L8.3,-16.6 L28.3,-28.3 L16.6,-8.3 L40,0 L16.6,8.3 L28.3,28.3 L8.3,16.6 L0,40 L-8.3,16.6 L-28.3,28.3 L-16.6,8.3 L-40,0 L-16.6,-8.3 L-28.3,-28.3 L-8.3,-16.6 Z"/>
        <path d="M0,-18 L12.7,-12.7 L18,0 L12.7,12.7 L0,18 L-12.7,12.7 L-18,0 L-12.7,-12.7 Z" opacity="0.45"/>
      </g>
      <g id="k4g">
        <path d="M0,-14 L6,0 L0,14 L-6,0 Z"/>
      </g>
    </defs>
    <use href="#s8g" x="55"  y="55"/>
    <use href="#s8g" x="165" y="55"/>
    <use href="#s8g" x="55"  y="165"/>
    <use href="#s8g" x="165" y="165"/>
    <use href="#s8g" x="110" y="110"/>
    <use href="#k4g" x="110" y="55"/>
    <use href="#k4g" x="110" y="165"/>
    <use href="#k4g" x="55"  y="110"/>
    <use href="#k4g" x="165" y="110"/>
    <g opacity="0.55">
      <path d="M 63.3,63.3 L 82.5,55 L 101.7,63.3 L 110,82.5 L 101.7,101.7 L 82.5,110 L 63.3,101.7 L 55,82.5 Z"/>
      <path d="M 118.3,63.3 L 137.5,55 L 156.7,63.3 L 165,82.5 L 156.7,101.7 L 137.5,110 L 118.3,101.7 L 110,82.5 Z"/>
      <path d="M 63.3,118.3 L 82.5,110 L 101.7,118.3 L 110,137.5 L 101.7,156.7 L 82.5,165 L 63.3,156.7 L 55,137.5 Z"/>
      <path d="M 118.3,118.3 L 137.5,110 L 156.7,118.3 L 165,137.5 L 156.7,156.7 L 137.5,165 L 118.3,156.7 L 110,137.5 Z"/>
    </g>
  </svg>
);

const TazhibCorner = ({ color = 'var(--saffron)' }) => (
  <svg viewBox="0 0 80 80" fill="none" stroke={color} strokeWidth="1" strokeLinecap="round" strokeLinejoin="round" style={{ width: 60, height: 60, color }}>
    {/* Islimi corner: cusped arch + primary rumi vine + split-leaf palmette. */}
    <path d="M 2,76 L 2,10 Q 2,4 8,4 L 76,4" opacity="0.45"/>
    <path d="M 4,76 C 14,52 32,40 56,32 C 66,28 72,22 76,14"/>
    <g transform="translate(22,56) rotate(-45)">
      <path d="M 0,0 C -3,-6 -10,-7 -14,-3 C -17,0 -15,4 -11,5 C -7,6 -4,3 -3,0"/>
      <path d="M 0,0 C 3,-6 10,-7 14,-3 C 17,0 15,4 11,5 C 7,6 4,3 3,0"/>
      <path d="M 0,0 L 0,-10"/>
    </g>
    <g transform="translate(50,28) rotate(-20)">
      <path d="M 0,0 C -2,-4 -7,-5 -10,-2 C -12,1 -10,4 -7,4 C -5,4 -3,2 -2,0"/>
      <path d="M 0,0 C 2,-4 7,-5 10,-2 C 12,1 10,4 7,4 C 5,4 3,2 2,0"/>
      <path d="M 0,0 L 0,-7"/>
    </g>
    <circle cx="12" cy="58" r="1.2" fill={color}/>
    <circle cx="66" cy="16" r="1.2" fill={color}/>
  </svg>
);

const RuleMotif = ({ color = 'var(--desert-rock)' }) => (
  <svg viewBox="0 0 400 24" fill="none" stroke={color} strokeWidth="1" strokeLinecap="round" strokeLinejoin="round" style={{ width: '100%', height: 18, color, opacity: 0.6 }}>
    {/* Two parallel straps broken by a centre 8-point star and two kite-4s.
        Classical zellige border / ta'zib rule. */}
    <line x1="0"   y1="8"  x2="148" y2="8"/>
    <line x1="172" y1="8"  x2="228" y2="8"/>
    <line x1="252" y1="8"  x2="400" y2="8"/>
    <line x1="0"   y1="16" x2="148" y2="16"/>
    <line x1="172" y1="16" x2="228" y2="16"/>
    <line x1="252" y1="16" x2="400" y2="16"/>
    <g transform="translate(160,12)"><path d="M0,-5 L2,0 L0,5 L-2,0 Z"/></g>
    <g transform="translate(240,12)"><path d="M0,-5 L2,0 L0,5 L-2,0 Z"/></g>
    <g transform="translate(200,12)">
      <path d="M0,-9 L1.9,-3.7 L7.4,-3.7 L3.7,0 L7.4,3.7 L1.9,3.7 L0,9 L-1.9,3.7 L-7.4,3.7 L-3.7,0 L-7.4,-3.7 L-1.9,-3.7 Z"/>
      <path d="M0,-4 L2.8,-2.8 L4,0 L2.8,2.8 L0,4 L-2.8,2.8 L-4,0 L-2.8,-2.8 Z" opacity="0.5"/>
    </g>
  </svg>
);

const EightPointStar = ({ size = 14, color = 'currentColor', filled = false }) => (
  <svg width={size} height={size} viewBox="-10 -10 20 20" fill={filled ? color : 'none'} stroke={color} strokeWidth="1" strokeLinejoin="round">
    {/* True 8-point star from two overlaid squares (45° offset). */}
    <path d="M0,-9 L1.9,-3.7 L7.4,-3.7 L3.7,0 L7.4,3.7 L1.9,3.7 L0,9 L-1.9,3.7 L-7.4,3.7 L-3.7,0 L-7.4,-3.7 L-1.9,-3.7 Z"/>
  </svg>
);

Object.assign(window, { StarGridMotif, TazhibCorner, RuleMotif, EightPointStar });
