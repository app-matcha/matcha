import React from "react";
import { Card, CardContent } from "../../../../components/ui/card";

export const DashboardWrapperSection = (): JSX.Element => {
  // Feature data for mapping
  const features = [
    {
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-smartphone-1.png&r=0&g=0&b=0",
      title: "Swipe.",
      description: "Swipe through nearby\neats as easily as matching.",
    },
    {
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-favorite-2.png&r=0&g=0&b=0",
      title: "Save.",
      description: "Save tasty picks for cravings\nor future adventures.",
    },
    {
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2013/png/iconmonstr-eat-2.png&r=0&g=0&b=0",
      title: "Eat.",
      description: "Pick, decide, and go—\nfast. No endless scrolling.",
    },
  ];

  return (
    <section id="how-it-works" className="flex flex-col w-full max-w-[390px] items-start justify-center py-10">
      {features.map((feature, index) => (
        <div
          key={`feature-${index}`}
          className="flex flex-col items-start justify-center gap-5 pb-10 w-full"
        >
          <Card className="flex items-center justify-center w-full h-[254px] bg-wild-sand rounded-[20px] border-none">
            <CardContent className="flex items-center justify-center p-0 h-full w-full">
              <div className="w-24 h-24 flex items-center justify-center">
                <img
                  className="w-full h-full"
                  alt={`${feature.title} icon`}
                  src={feature.icon}
                />
              </div>
            </CardContent>
          </Card>

          <div className="flex flex-col items-start gap-[9.3px] w-full">
            <div className="inline-flex flex-col items-start">
              <h3 className="font-heading-3 text-black whitespace-nowrap">
                {feature.title}
              </h3>
            </div>

            <div className="flex flex-col w-[250px] items-start">
              <p className="[font-family:'Inter_Variable-Medium',Helvetica] font-medium text-dusty-gray text-lg tracking-[-0.18px] leading-[21.6px]">
                {feature.description.split("\n").map((line, i) => (
                  <React.Fragment key={i}>
                    {line}
                    {i < feature.description.split("\n").length - 1 && <br />}
                  </React.Fragment>
                ))}
              </p>
            </div>
          </div>
        </div>
      ))}
    </section>
  );
};
