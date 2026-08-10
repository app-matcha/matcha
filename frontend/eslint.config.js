// https://docs.expo.dev/guides/using-eslint/
const { defineConfig } = require('eslint/config');
const expoConfig = require("eslint-config-expo/flat");

module.exports = defineConfig([
  expoConfig,
  {
    ignores: ["dist/*", ".expo/*"],
  },
  {
    // MIGRATION BASELINE — do not add files to this list.
    //
    // These four files predate linting and trip React's newer hook rules
    // (22 errors, 19 of them react-hooks/refs in RestaurantSwiper.tsx, which
    // drives its animation through Animated.Value refs + PanResponder).
    // Downgraded to warnings so CI enforces the rules on all new code while
    // the existing violations stay visible instead of being silenced.
    //
    // Burn-down, roughly in order of effort:
    //   - Account.tsx, MapBackground.native.tsx, MapScreen.tsx each have a
    //     single react-hooks/immutability error: a useEffect calls a function
    //     declared below it. Move the declaration above the effect.
    //   - RestaurantSwiper.tsx needs a real pass over its ref usage.
    files: [
      "src/components/RestaurantSwiper.tsx",
      "src/components/Account.tsx",
      "src/components/map/MapBackground.native.tsx",
      "src/components/map/MapScreen.tsx",
    ],
    rules: {
      "react-hooks/refs": "warn",
      "react-hooks/immutability": "warn",
      "react-hooks/set-state-in-effect": "warn",
    },
  },
]);
