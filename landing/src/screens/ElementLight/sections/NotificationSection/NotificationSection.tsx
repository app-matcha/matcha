import { Card, CardContent } from "../../../../components/ui/card";

export const NotificationSection = (): JSX.Element => {
  // Feature card data for mapping
  const featureCards = [
    {
      id: 1,
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-time-2.png&r=0&g=0&b=0",
      title: "Decision relief.",
      description:
        "No more endless lists—just thumbs up or down. We streamline your choice.",
    },
    {
      id: 2,
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-gear-1.png&r=0&g=0&b=0",
      title: "Personalized vibes.",
      description:
        "AI-driven picks by taste, mood, & food mood. Always fresh, never boring.",
    },
    {
      id: 3,
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-user-14.png&r=0&g=0&b=0",
      title: "Social & fun.",
      description: "See what's trending with friends. Eat local, eat bold!",
    },
  ];

  return (
    <section className="flex flex-col w-full max-w-[350px] items-center justify-center py-10 mx-auto">
      {featureCards.map((card) => (
        <div
          key={card.id}
          className="flex flex-col w-full items-center justify-center gap-5 pb-10"
        >
          <Card className="w-full bg-wild-sand rounded-[20px] border-none">
            <CardContent className="flex items-center justify-center p-[124px]">
              <div className="w-24 h-24 flex items-center justify-center">
                <img
                  className="w-full h-full"
                  alt="Feature icon"
                  src={card.icon}
                />
              </div>
            </CardContent>
          </Card>

          <div className="inline-flex flex-col items-start gap-[9.3px] pr-[30px] w-full">
            <h3 className="w-full [font-family:'Inter_Variable-Medium',Helvetica] font-medium text-black text-2xl tracking-[-0.48px] leading-6">
              {card.title}
            </h3>
            <p className="w-full [font-family:'Inter_Variable-Medium',Helvetica] font-medium text-dusty-gray text-lg tracking-[-0.18px] leading-[21.6px]">
              {card.description}
            </p>
          </div>
        </div>
      ))}
    </section>
  );
};
