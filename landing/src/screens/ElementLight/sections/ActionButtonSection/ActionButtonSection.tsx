import { Card, CardContent } from "../../../../components/ui/card";

export const ActionButtonSection = (): JSX.Element => {
  // Testimonial data for mapping
  const testimonials = [
    {
      quote: "Never thought choosing dinner could feel so easy and fun.",
      name: "Lia M.",
      role: "Street Food Fan",
    },
    {
      quote: "Swipe, drool, decide—my new fave foodie ritual.",
      name: "André J.",
      role: "App Beta User",
    },
    {
      quote: "The AI picks always match my mood. Way better than lists.",
      name: "Sofia Q.",
      role: "Frequent Diner",
    },
  ];

  return (
    <section className="flex flex-col w-full max-w-[390px] items-start gap-10 py-10">
      <div className="flex flex-col items-start justify-center w-full">
        <div className="flex flex-col w-full items-start">
          <h2 className="font-heading-2 text-black">
            Foodies approve.
          </h2>
        </div>

        <div className="flex flex-col w-full items-start">
          <h3 className="font-heading-2 text-dusty-gray">
            Early testers share their cravings:
          </h3>
        </div>
      </div>

      <div className="flex flex-col items-center justify-center gap-5 w-full">
        {testimonials.map((testimonial, index) => (
          <Card
            key={`testimonial-${index}`}
            className="w-full bg-wild-sand rounded-[20px]"
          >
            <CardContent className="flex flex-col items-start gap-5 p-5">
              <div className="flex flex-col items-start w-full">
                <p className="[font-family:'Inter',Helvetica] font-medium text-boulder text-[15px] tracking-[-0.15px] leading-[21px]">
                  &quot;{testimonial.quote}&quot;
                </p>
              </div>

              <div className="flex flex-col items-start w-full">
                <div className="flex flex-col items-start w-full">
                  <p className="font-inter-medium  text-black    whitespace-nowrap ">
                    {testimonial.name}
                  </p>
                </div>

                <div className="flex flex-col items-start w-full -mt-px">
                  <p className="font-inter-medium  text-dusty-gray    whitespace-nowrap ">
                    {testimonial.role}
                  </p>
                </div>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
    </section>
  );
};
