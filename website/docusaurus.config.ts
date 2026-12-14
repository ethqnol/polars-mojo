import {themes as prismThemes} from 'prism-react-renderer';
import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const config: Config = {
  title: 'molars',
  tagline: 'Native Polars DataFrame bindings for Mojo via the Apache Arrow C Data Interface',

  url: 'https://molars.strata-ml.dev',
  baseUrl: '/',

  organizationName: 'ethqnol',
  projectName: 'polars-mojo',

  onBrokenLinks: 'throw',

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  markdown: {
    format: 'detect',
    hooks: {
      onBrokenMarkdownLinks: 'throw',
    },
  },

  stylesheets: [
    {
      href: 'https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600;700&display=swap',
      type: 'text/css',
    },
  ],

  presets: [
    [
      'classic',
      {
        docs: {
          path: '../docs',
          routeBasePath: 'docs',
          sidebarPath: './sidebars.ts',
          editUrl: 'https://github.com/ethqnol/polars-mojo/tree/main/docs/',
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
      } satisfies Preset.Options,
    ],
  ],

  themes: [
    [
      '@easyops-cn/docusaurus-search-local',
      {
        hashed: true,
        docsDir: '../docs',
        docsRouteBasePath: '/docs',
        indexBlog: false,
        highlightSearchTermsOnTargetPage: true,
      },
    ],
  ],

  themeConfig: {
    colorMode: {
      defaultMode: 'light',
      disableSwitch: false,
      respectPrefersColorScheme: true,
    },
    navbar: {
      title: 'molars',
      items: [
        {
          type: 'docSidebar',
          sidebarId: 'docsSidebar',
          position: 'left',
          label: 'Docs',
        },
        {
          to: '/docs/dataframe',
          label: 'DataFrame',
          position: 'left',
        },
        {
          to: '/docs/series',
          label: 'Series & SIMD',
          position: 'left',
        },
        {
          to: '/docs/api-reference',
          label: 'API',
          position: 'left',
        },
        {
          href: 'https://github.com/ethqnol/polars-mojo',
          label: 'GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'light',
      links: [
        {
          title: 'Guides',
          items: [
            {label: 'Overview', to: '/docs'},
            {label: 'Getting Started', to: '/docs/getting-started'},
            {label: 'DataFrame API', to: '/docs/dataframe'},
            {label: 'Series & SIMD', to: '/docs/series'},
            {label: 'SQL Engine', to: '/docs/sql'},
          ],
        },
        {
          title: 'Internals',
          items: [
            {label: 'Arrow C Data Interface', to: '/docs/arrow-abi'},
            {label: 'Architecture & Memory', to: '/docs/architecture'},
            {label: 'API Reference', to: '/docs/api-reference'},
          ],
        },
        {
          title: 'Project',
          items: [
            {label: 'GitHub', href: 'https://github.com/ethqnol/polars-mojo'},
            {
              label: 'Modular Community',
              href: 'https://prefix.dev/channels/modular-community',
            },
            {
              label: 'MIT License',
              href: 'https://github.com/ethqnol/polars-mojo/blob/main/LICENSE',
            },
          ],
        },
      ],
      copyright: 'polars-mojo (molars), MIT License',
    },
    prism: {
      theme: prismThemes.github,
      darkTheme: prismThemes.vsDark,
      additionalLanguages: ['rust', 'bash', 'toml', 'sql', 'python'],
    },
  } satisfies Preset.ThemeConfig,
};

export default config;
