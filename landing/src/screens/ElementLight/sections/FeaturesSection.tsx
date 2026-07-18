type Feature = {
  title: string;
  desc: string;
  color: string;
};

const FEATURES: Feature[] = [
  {
    title: "Decision relief.",
    desc: "No more endless lists, just thumbs up or down. We streamline your choice.",
    color: "#FF6B35",
  },
  {
    title: "Personalized vibes.",
    desc: "AI-driven picks by taste, mood & food mood. Always fresh, never boring.",
    color: "#2EC4B6",
  },
  {
    title: "Social & fun.",
    desc: 'Group Mode ends the "where do we eat" debate. Eat local, eat bold!',
    color: "#FFD166",
  },
];

export const FeaturesSection = (): JSX.Element => {
  return (
    <section className="flex justify-center bg-matcha-ink">
      <div className="flex flex-col gap-12 w-full max-w-[1120px] px-6 py-[88px]">
        <h2
          className="m-0 font-poppins font-semibold tracking-[-0.02em] leading-[1.25] text-white max-w-[640px] text-balance"
          style={{ fontSize: "clamp(28px,4vw,40px)" }}
        >
          Built for hungry people who{" "}
          <span className="text-matcha-yellow">hate deciding</span>.
        </h2>
        <div className="grid grid-cols-[repeat(auto-fit,minmax(260px,1fr))] gap-10">
          {FEATURES.map((feature) => (
            <div
              key={feature.title}
              className="flex flex-col gap-3 pt-5 border-t-[3px]"
              style={{ borderTopColor: feature.color }}
            >
              <h3 className="m-0 font-poppins font-semibold text-xl text-white">
                {feature.title}
              </h3>
              <p className="m-0 text-base leading-[1.55] text-[#999999] text-pretty">
                {feature.desc}
              </p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};
