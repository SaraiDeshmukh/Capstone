type MascotProps = { size?: number; className?: string };

export function Mascot({ size = 120, className }: MascotProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 200 200"
      fill="none"
      className={className}
      aria-hidden="true"
    >
      {/* book base */}
      <path
        d="M30 140 L100 120 L170 140 L170 165 L100 145 L30 165 Z"
        fill="var(--sun)"
        stroke="var(--ink)"
        strokeWidth="4"
        strokeLinejoin="round"
      />
      {/* open pages */}
      <path
        d="M50 80 Q75 70 100 85 Q125 70 150 80 L150 130 Q125 120 100 135 Q75 120 50 130 Z"
        fill="var(--card)"
        stroke="var(--ink)"
        strokeWidth="4"
        strokeLinejoin="round"
      />
      <line x1="100" y1="85" x2="100" y2="135" stroke="var(--ink)" strokeWidth="3" />
      <line x1="62" y1="95" x2="92" y2="92" stroke="var(--ink)" strokeWidth="2" opacity=".5" />
      <line x1="62" y1="105" x2="90" y2="103" stroke="var(--ink)" strokeWidth="2" opacity=".5" />
      <line x1="110" y1="92" x2="138" y2="95" stroke="var(--ink)" strokeWidth="2" opacity=".5" />
      <line x1="110" y1="103" x2="138" y2="105" stroke="var(--ink)" strokeWidth="2" opacity=".5" />
      {/* head */}
      <circle cx="100" cy="55" r="28" fill="var(--berry)" stroke="var(--ink)" strokeWidth="4" />
      {/* eyes closed reading */}
      <path d="M88 55 q4 -5 8 0" stroke="var(--ink)" strokeWidth="3" strokeLinecap="round" fill="none" />
      <path d="M104 55 q4 -5 8 0" stroke="var(--ink)" strokeWidth="3" strokeLinecap="round" fill="none" />
      <path d="M94 67 q6 4 12 0" stroke="var(--ink)" strokeWidth="3" strokeLinecap="round" fill="none" />
      {/* sparkle */}
      <g stroke="var(--ink)" strokeWidth="3" strokeLinecap="round">
        <line x1="40" y1="40" x2="40" y2="50" />
        <line x1="35" y1="45" x2="45" y2="45" />
      </g>
      <g stroke="var(--ink)" strokeWidth="3" strokeLinecap="round">
        <line x1="160" y1="55" x2="160" y2="63" />
        <line x1="156" y1="59" x2="164" y2="59" />
      </g>
    </svg>
  );
}
