import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  docsSidebar: [
    {
      type: 'category',
      label: 'Getting Started',
      collapsed: false,
      items: ['index', 'getting-started'],
    },
    {
      type: 'category',
      label: 'Core Guides',
      collapsed: false,
      items: ['dataframe', 'series', 'sql'],
    },
    {
      type: 'category',
      label: 'Internals',
      collapsed: false,
      items: ['arrow-abi', 'architecture'],
    },
    {
      type: 'category',
      label: 'Reference',
      collapsed: false,
      items: ['api-reference'],
    },
  ],
};

export default sidebars;
