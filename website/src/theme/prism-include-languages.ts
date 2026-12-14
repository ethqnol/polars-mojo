import siteConfig from '@generated/docusaurus.config';
import type * as PrismNamespace from 'prismjs';

export default function prismIncludeLanguages(
  PrismObject: typeof PrismNamespace,
): void {
  const {
    themeConfig: {prism},
  } = siteConfig;
  const {additionalLanguages} = prism as {additionalLanguages: string[]};

  const PrismBefore = globalThis.Prism;
  globalThis.Prism = PrismObject;

  additionalLanguages.forEach((lang) => {
    if (lang === 'php') {
      require('prismjs/components/prism-markup-templating.js');
    }
    require(`prismjs/components/prism-${lang}`);
  });

  if (!PrismObject.languages.python) {
    require('prismjs/components/prism-python');
  }

  PrismObject.languages.mojo = PrismObject.languages.extend('python', {
    keyword:
      /\b(?:__guard|alias|and|as|assert|break|case|class|comptime|continue|def|deinit|elif|else|except|finally|for|from|if|imm|import|in|is|match|mut|not|or|out|pass|raise|raises|ref|return|Self|struct|trait|try|var|while|with|yield)\b/,
    builtin:
      /\b(?:Bool|DType|Dict|Error|Float32|Float64|Int|Int32|Int64|List|None|NoneType|Optional|Pointer|SIMD|Span|StaticString|String|Tuple|UInt8|UInt32|UInt64|chr|len|open|print|range)\b/,
    decorator: {
      pattern: /(^\s*)@\w+/m,
      lookbehind: true,
      alias: 'annotation',
    },
  });

  delete (globalThis as {Prism?: typeof PrismNamespace}).Prism;
  if (typeof PrismBefore !== 'undefined') {
    globalThis.Prism = PrismBefore;
  }
}
