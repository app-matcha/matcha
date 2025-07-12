# Matcha Landing Page

A modern, responsive landing page for the Matcha application built with React, Vite, and Tailwind CSS.

## Tech Stack

- **Framework**: React 18
- **Build Tool**: Vite
- **Styling**: Tailwind CSS
- **UI Components**: Radix UI
- **Icons**: Lucide React
- **Language**: TypeScript

## Prerequisites

Before you begin, ensure you have the following installed:
- [Node.js](https://nodejs.org/en/) (v16 or higher)
- npm or yarn package manager

## Getting Started

1. **Install dependencies**
   ```bash
   npm install
   ```

2. **Start the development server**
   ```bash
   npm run dev
   ```
   
   The application will be available at [http://localhost:5173/](http://localhost:5173/)

3. **Build for production**
   ```bash
   npm run build
   ```
   
   The built files will be available in the `dist/` directory.

## Available Scripts

- `npm run dev` - Start development server with hot reload
- `npm run build` - Build the project for production

## Project Structure

```
landing/
├── src/
│   ├── components/     # Reusable UI components
│   ├── lib/           # Utility functions
│   └── screens/       # Page components
├── index.html         # Entry HTML file
├── package.json       # Project dependencies
├── tailwind.config.js # Tailwind CSS configuration
├── tsconfig.json      # TypeScript configuration
└── vite.config.ts     # Vite configuration
```

## Deployment

This project is automatically deployed to GitHub Pages when changes are pushed to the `develop` branch. The deployment is handled by GitHub Actions workflow.
