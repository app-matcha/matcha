import React from "react";

export const HeaderSection = (): JSX.Element => {
  // Define badge data for easy mapping
  const badges = [
    {
      id: 1,
      text: "Eater",
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-star-3.png&r=170&g=170&b=170",
      position: { row: 1, order: 1 },
      iconSize: "w-4 h-4",
    },
    {
      id: 2,
      text: "Visão",
      icon: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
      position: { row: 1, order: 2 },
      iconSize: "w-[17px] h-[17px]",
    },
    {
      id: 3,
      text: "Time Out",
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-time-2.png&r=170&g=170&b=170",
      position: { row: 1, order: 3 },
      iconSize: "w-[19px] h-4",
    },
    {
      id: 4,
      text: "Sabor",
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-star-3.png&r=170&g=170&b=170",
      position: { row: 2, order: 1 },
      iconSize: "w-4 h-4",
    },
    {
      id: 5,
      text: "Delicious",
      icon: "https://iconmonstr.com/wp-content/g/gd/makefg.php?i=../releases/preview/2012/png/iconmonstr-thumb-15.png&r=170&g=170&b=170",
      position: { row: 2, order: 2 },
      iconSize: "w-[17px] h-[17px]",
    },
  ];

  // Group badges by row
  const row1Badges = badges.filter((badge) => badge.position.row === 1);
  const row2Badges = badges.filter((badge) => badge.position.row === 2);

  return (
    <section className="w-full max-w-[350px] py-5 space-y-4">
      <div className="flex flex-wrap gap-4">
        {row1Badges.map((badge) => (
          <div
            key={badge.id}
            className="inline-flex items-center justify-center gap-2.5"
          >
            <div
              className={`flex flex-col items-start justify-center relative ${badge.iconSize}`}
            >
              <img
                className="relative flex-1 self-stretch w-full grow"
                alt="Icon"
                src={badge.icon}
              />
            </div>
            <div className="inline-flex flex-col items-start relative">
              <div className="flex flex-col items-start relative self-stretch w-full">
                <span className="relative w-fit mt-[-1.00px] font-inter-semibold  text-silver-chalice    whitespace-nowrap ">
                  {badge.text}
                </span>
              </div>
            </div>
          </div>
        ))}
      </div>

      <div className="flex flex-wrap gap-4 justify-center">
        {row2Badges.map((badge) => (
          <div
            key={badge.id}
            className="inline-flex items-center justify-center gap-2.5"
          >
            <div
              className={`flex flex-col items-start justify-center relative ${badge.iconSize}`}
            >
              <img
                className="relative flex-1 self-stretch w-full grow"
                alt="Icon"
                src={badge.icon}
              />
            </div>
            <div className="inline-flex flex-col items-start relative">
              <div className="flex flex-col items-start relative self-stretch w-full">
                <span className="relative w-fit mt-[-1.00px] font-inter-semibold  text-silver-chalice    whitespace-nowrap ">
                  {badge.text}
                </span>
              </div>
            </div>
          </div>
        ))}
      </div>
    </section>
  );
};
