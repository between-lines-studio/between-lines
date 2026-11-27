const types = [
  'feat',
  'fix',
  'refactor',
  'perf',
  'docs',
  'test',
  'chore',
  'ci',
  'art',
  'audio',
  'level',
  'ui',
];

const headerPattern =
  /^([a-z]+)\(([a-z0-9][a-z0-9_-]*)\)!?: (BLS-[1-9]\d*) (\S(?:.*\S)?)$/;

export default {
  extends: ['@commitlint/config-conventional'],

  defaultIgnores: false,

  plugins: [
    {
      rules: {
        'bls-commit-format': ({ header }) => {
          const match = header?.match(headerPattern);

          if (!match) {
            return [
              false,
              'Expected format: type(scope): BLS-123 imperative summary',
            ];
          }

          const [, , , , summary] = match;

          if (summary.length >= 72) {
            return [
              false,
              'Summary must be under 72 characters.',
            ];
          }

          if (summary.endsWith('.')) {
            return [
              false,
              'Summary must not end with a period.',
            ];
          }

          return [true];
        },
      },
    },
  ],

  rules: {
    'bls-commit-format': [2, 'always'],

    'type-enum': [2, 'always', types],
    'type-empty': [2, 'never'],
    'type-case': [2, 'always', 'lower-case'],

    'scope-empty': [2, 'never'],
    'scope-case': [2, 'always', 'lower-case'],

    'subject-empty': [2, 'never'],
    'subject-full-stop': [2, 'never', '.'],

    'subject-case': [0],
    'header-max-length': [0],

    'body-leading-blank': [2, 'always'],
    'footer-leading-blank': [2, 'always'],

    'body-max-line-length': [0],
    'footer-max-line-length': [0],
  },

  helpUrl: 'https://www.conventionalcommits.org/',
};