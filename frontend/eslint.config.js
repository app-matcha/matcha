const { defineConfig } = require('eslint/config');
const expoConfig = require("eslint-config-expo/flat");

module.exports = defineConfig([
  expoConfig,
  {
    ignores: ["dist/*", ".expo/*"],
  },
  {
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
