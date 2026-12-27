# Contributing Guidelines

Thank you for your interest in contributing to this project! To ensure a smooth and effective collaboration, please follow these simple guidelines.

## How to Contribute

1. **Fork the repository**
   Create a personal copy of the repository by [forking it on GitHub](https://github.com/LukeHackett/vite-plugin-build-info-file/fork). You can make changes in your fork and submit a pull request.

2. **Clone your fork**
   Clone the forked repository to your local machine:

   ```bash
   git clone https://github.com/your-username/vite-plugin-build-info-file.git
   ```

3. **Create a new branch**
   It's important to make changes in a separate branch, not on `main`. Create a new branch for your work:

   ```bash
   git checkout -b your-branch-name
   ```

4. **Make your changes**
   Make the necessary changes to the codebase. Be sure to follow the project's coding conventions and maintain readability. See [Development Setup](#development-setup) for how to install the tooling and check your work.

5. **Commit your changes**
   Once you're satisfied with the changes, commit them with a clear message describing the modifications:

   ```bash
   git add .
   git commit -m "Your detailed commit message"
   ```

6. **Push your changes**
   Push your branch to your fork:

   ```bash
   git push origin your-branch-name
   ```

7. **Create a pull request**
   Open a pull request (PR) from your fork's branch to the main repository. Provide a clear description of the changes and why they’re necessary.
   Make sure the pull request has a label (see [Labelling Pull Requests](#labelling-pull-requests)).

## Development Setup

You need Node.js 22 or later. The version in [`.nvmrc`](./.nvmrc) is the one CI uses for linting and publishing, so `nvm use` picks the right one. The tests run on Node 22, 24, and 26.

```bash
npm ci
```

| Command                  | What it does                                               |
| ------------------------ | ---------------------------------------------------------- |
| `npm run validate`       | Runs Biome, the spell check, and the TypeScript type check |
| `npm test`               | Runs the unit tests with Vitest and checks the coverage    |
| `npm run build`          | Builds the package into `dist`                             |
| `npm start`              | Rebuilds the package when a file changes                   |
| `npm run lint:biome:fix` | Fixes formatting and auto-fixable lint problems            |

CI runs the same checks on every pull request, so run `npm run validate` and `npm test` before you push.

## Labelling Pull Requests

Every pull request should have at least one label. Labels decide which section of the release notes the change appears in (see [`.github/release.yml`](./.github/release.yml)). A pull request without a matching label is listed under "Other Changes".

| Label                | Use it for                                                   | Release notes section |
| -------------------- | ------------------------------------------------------------ | --------------------- |
| `breaking-change`    | Changes that are not backwards compatible                    | Breaking Changes      |
| `security`           | Fixes or hardening for a security issue                      | Security              |
| `enhancement`        | New functionality or improvements                            | New Features          |
| `bug`                | Bug fixes                                                    | Bug Fixes             |
| `documentation`      | Documentation-only changes                                   | Documentation         |
| `dependencies`       | Dependency updates                                           | Dependencies          |
| `chore`              | Changes that do not affect behaviour, such as CI and tooling | Maintenance           |
| `ignore-for-release` | Changes that should not appear in the release notes          | Excluded              |

If a pull request fits more than one label, it appears under the first matching section in the order listed above. Add `breaking-change` whenever existing users would need to change something.

GitHub only lets maintainers add labels, so if you are contributing from a fork, say which label fits best in the pull request description and a maintainer will apply it. Maintainers should check that a label is set before merging.

## Releasing

Maintainers only.

1. Make sure `main` is green and every PR since the last release has a label (see [Labelling Pull Requests](#labelling-pull-requests)).
2. Go to **Releases → Draft a new release**.
3. Create a new tag named `vMAJOR.MINOR.PATCH`, for example `v1.2.3`, targeting `main`. For a pre-release use `vMAJOR.MINOR.PATCH-NAME.N`, for example `v1.0.0-rc.1`, and tick **Set as a pre-release**.
4. Click **Generate release notes**, which groups PRs by label using [`.github/release.yml`](./.github/release.yml). Edit the notes if needed.
5. Click **Publish release**.

Publishing triggers the [Release workflow](./.github/workflows/release.yml). It checks the tag is valid semver, matches the pre-release checkbox, and points at a commit that is on `main`. It then runs `npm run validate` and `npm test`, sets the package version from the tag, builds, and publishes to npm with provenance. It authenticates with npm through trusted publishing, so no npm token is stored in the repository. Stable releases go to the `latest` dist-tag and pre-releases go to `next`.

If the workflow fails, fix the cause and re-run it from the Actions tab. The release stays on GitHub, so nothing needs to be recreated. If the tag itself is wrong, delete the release and its tag and start again. A release created from a commit that is not on `main`, for example from an unmerged branch, is rejected before anything is published.

## Code of Conduct

Please adhere to our [Code of Conduct](./CODE_OF_CONDUCT.md) when interacting with other contributors. We aim to create a respectful and welcoming community for all.

## Issues

Before opening a new issue, check if the problem or feature request is already reported. If it's not, feel free to create a new issue with a clear description.

## Review Process

Once you've submitted your pull request, it will be reviewed by the maintainers. Be prepared for feedback and make any necessary revisions.

## Additional Notes

- **Tests**: Write tests to accompany your changes. CI fails if coverage drops below 100%.
- **Documentation**: Update documentation to reflect any significant changes.
- **Consistency**: Ensure your code follows the project’s style guide.

We appreciate your contributions and look forward to collaborating with you!
