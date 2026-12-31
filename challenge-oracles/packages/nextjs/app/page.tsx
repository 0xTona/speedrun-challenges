import Image from "next/image";
import Link from "next/link";

const oracles = [
  {
    name: "Optimistic Oracle",
    href: "/optimistic",
    description:
      "Ask a yes-or-no question, propose an answer or challenge a proposal during its three-minute dispute window.",
    action: "View assertions",
  },
  {
    name: "Whitelist Oracle",
    href: "/whitelist",
    description: "Compare price feeds and see how the median changes as reports older than 24 seconds drop out.",
    action: "View price feeds",
  },
  {
    name: "Staking Oracle",
    href: "/staking",
    description:
      "Stake ORA to report prices, finalize a 24-block period and check which reports differ from the median by more than 10%.",
    action: "View nodes",
  },
];

export default function Home() {
  return (
    <main className="mx-auto w-full max-w-6xl px-6 py-10">
      <div className="text-center">
        <span className="badge badge-primary">Speedrun Ethereum #5</span>
        <h1 className="mt-4 text-4xl font-bold">Oracles on Sepolia</h1>
        <Image className="mx-auto my-6 rounded-2xl" src="/hero.png" width={727} height={231} alt="" priority />
      </div>
      <div className="grid gap-5 md:grid-cols-3">
        {oracles.map(({ name, href, description, action }) => (
          <section className="flex flex-col rounded-2xl bg-base-100 p-6 shadow-sm" key={href}>
            <h2 className="text-xl font-bold">{name}</h2>
            <p className="grow">{description}</p>
            <Link className="btn btn-primary mt-3" href={href}>
              {action}
            </Link>
          </section>
        ))}
      </div>
      <p className="text-center text-sm">
        Use test ETH only. In this demo, anyone can update a SimpleOracle price or settle a dispute through Decider.
      </p>
    </main>
  );
}
