import { createFileRoute, Link } from "@tanstack/react-router";
import { ArrowLeft, ArrowRight, Gamepad2, BarChart3, ClipboardCheck, Flame } from "lucide-react";
import { Mascot } from "@/components/readflow/Mascot";

export const Route = createFileRoute("/dashboard")({
  component: Dashboard,
  head: () => ({
    meta: [
      { title: "Your Dashboard — ReadFlow" },
      { name: "description", content: "Pick today's reading adventure on your ReadFlow dashboard." },
    ],
  }),
});

function Dashboard() {
  return (
    <main className="min-h-screen px-5 py-6 md:py-10">
      <div className="mx-auto max-w-5xl">
        {/* Top bar */}
        <div className="flex items-center justify-between">
          <Link
            to="/"
            className="inline-flex items-center gap-2 rounded-full border-2 border-foreground bg-card px-4 py-2 text-sm font-semibold shadow-pop hover:translate-y-[2px] hover:shadow-none transition"
          >
            <ArrowLeft className="h-4 w-4" /> Back
          </Link>
          <h1 className="font-display text-2xl font-bold md:text-3xl">Learning Dashboard</h1>
          <div className="flex items-center gap-2 rounded-full border-2 border-foreground bg-sun px-3 py-1.5 text-sm font-bold shadow-pop">
            <Flame className="h-4 w-4 text-berry" /> 7
          </div>
        </div>

        {/* Greeting card */}
        <section className="card-pop mt-8 p-7 md:p-10">
          <div className="flex flex-col items-start gap-6 md:flex-row md:items-center">
            <div className="shrink-0 rounded-3xl border-2 border-foreground bg-cream-soft p-3 shadow-pop">
              <Mascot size={96} />
            </div>
            <div className="flex-1">
              <p className="text-sm font-semibold uppercase tracking-wider text-muted-foreground">
                Welcome back
              </p>
              <h2 className="mt-1 font-display text-4xl font-extrabold md:text-5xl">
                Hi, Sarai! <span className="inline-block animate-pulse">👋</span>
              </h2>
              <p className="mt-3 text-lg text-muted-foreground">
                What would you like to do today?
              </p>

              <div className="mt-5 flex flex-wrap gap-2">
                <span className="chip bg-leaf/40">📖 Reading Lv. 4</span>
                <span className="chip bg-sky/40">🏅 12 badges</span>
                <span className="chip bg-sun/60">⚡ 420 XP</span>
              </div>
            </div>
          </div>
        </section>

        {/* Action tiles */}
        <section className="mt-8 grid gap-5">
          <ActionTile
            to="/activities"
            color="bg-sun"
            icon={<Gamepad2 className="h-7 w-7" strokeWidth={2.5} />}
            title="Go to Activities"
            subtitle="Explore reading games & challenges"
            badge="3 new"
          />
          <ActionTile
            to="/dashboard"
            color="bg-berry"
            textOnDark
            icon={<BarChart3 className="h-7 w-7" strokeWidth={2.5} />}
            title="View Progress Report"
            subtitle="See how much you've improved!"
          />
          <ActionTile
            to="/dashboard"
            color="bg-leaf"
            icon={<ClipboardCheck className="h-7 w-7" strokeWidth={2.5} />}
            title="Take CEFR Assessment"
            subtitle="Check your current reading level"
            badge="≈ 8 min"
          />
        </section>
      </div>
    </main>
  );
}

function ActionTile({
  to, color, icon, title, subtitle, badge, textOnDark,
}: {
  to: string; color: string; icon: React.ReactNode; title: string; subtitle: string; badge?: string; textOnDark?: boolean;
}) {
  const text = textOnDark ? "text-berry-foreground" : "text-foreground";
  const sub = textOnDark ? "text-berry-foreground/85" : "text-foreground/70";
  return (
    <Link
      to={to as never}
      className={`group flex items-center gap-5 rounded-3xl border-2 border-foreground ${color} ${text} p-5 shadow-pop-lg transition hover:translate-y-[3px] hover:shadow-none md:p-6`}
    >
      <div className="grid h-14 w-14 shrink-0 place-items-center rounded-2xl border-2 border-foreground bg-card text-foreground shadow-pop">
        {icon}
      </div>
      <div className="flex-1">
        <div className="flex items-center gap-2">
          <h3 className="font-display text-2xl font-extrabold md:text-3xl">{title}</h3>
          {badge && (
            <span className="rounded-full border-2 border-foreground bg-card px-2.5 py-0.5 text-xs font-bold text-foreground">
              {badge}
            </span>
          )}
        </div>
        <p className={`mt-1 text-base font-medium ${sub}`}>{subtitle}</p>
      </div>
      <div className="grid h-12 w-12 shrink-0 place-items-center rounded-full border-2 border-foreground bg-card text-foreground shadow-pop transition group-hover:rotate-12">
        <ArrowRight className="h-5 w-5" strokeWidth={2.5} />
      </div>
    </Link>
  );
}
