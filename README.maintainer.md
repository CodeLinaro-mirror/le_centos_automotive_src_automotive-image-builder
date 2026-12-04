# Automotive Image Builder – Maintainer Documentation

This document describes the process for maintaining Automotive Image Builder, including release creation and synchronization of upstream utility files.

## Release Process

The release itself is driven by CI, not manual steps in the GitLab UI. Follow these steps:

1. **Determine the version number:**
    - By default, [`version.py`](./aib/version.py)'s `__version__` already holds the next version to release — it's bumped automatically after every release.
    - To make a **minor** or **major** release (e.g., `0.8.0` or `1.0.0`) instead of the next patch, open a Merge Request updating `__version__` yourself before tagging.

2. **Tag the release:**
    - Push a git tag matching `__version__` exactly, e.g.:
      ```
      git tag 1.3.4
      git push origin 1.3.4
      ```
    - (Or create the tag from GitLab's UI under Repository → Tags → New tag. Don't use "New release" — CI creates the actual Release object in the next step, with the correct source tarball attached.)

3. **Let CI finish the release** (see the `deploy` stage in [`.gitlab-ci.yml`](./.gitlab-ci.yml), driven by [autopack](https://gitlab.com/CentOS/automotive/src/autopack) — see below):
    - `create-release` runs `autopack release`: creates the GitLab Release for the tag, with notes generated from the git shortlog since the previous release, and uploads the source tarball + checksum as release assets.
    - `propose-downstream` (only runs from `main` — see "Release/maintenance branches" below) runs `autopack propose`: downloads that release tarball, updates the CentOS distgit spec/sources, and opens an MR there. Merging that MR is what actually triggers the CBS package build.

4. **Verify the COPR build:**
    - Once the GitLab Release is created, Packit ([`.packit.yaml`](./.packit.yaml), `trigger: release`) triggers a build to the stable [`automotive-image-builder` COPR project](https://copr.fedorainfracloud.org/coprs/g/centos-automotive-sig/automotive-image-builder/builds/). Confirm it completes successfully.
    - This is separate from the CBS build triggered by merging the `propose-downstream` MR — both need to succeed independently.

## autopack

[autopack](https://gitlab.com/CentOS/automotive/src/autopack) is the tool behind the `create-release` and `propose-downstream` CI jobs above. It creates GitLab releases with source tarballs, and proposes the resulting version bump to a package's CentOS distgit repo as a merge request.

Its config lives in [`.autopack.yml`](./.autopack.yml) in this repo (autopack copies it into distgit as part of `propose`). `source.archive_cmd`, `spec_cmd`, and `version_cmd` are what CI actually runs to build the release tarball and spec, so treat changes to this file as part of the release pipeline, not just config — see autopack's own README for the full schema.

## Release/maintenance branches (e.g. `aib-1.2.x`)

When cutting a new `aib-<major>.<minor>.x` branch, on that branch's `.gitlab-ci.yml`:

- Delete the `propose-downstream` job entirely (keep `create-release`).
- In `bump-version`, change `merge_request.target` from `"$CI_DEFAULT_BRANCH"` to the branch's own name (e.g. `"aib-1.2.x"`), so version bumps land on the branch instead of `main`.

See [!813](https://gitlab.com/CentOS/automotive/src/automotive-image-builder/-/merge_requests/813) for an example.

## Updating and Syncing Files

This project uses [git-crossref](https://github.com/aesteve-rh/git-crossref) to synchronize utility files from upstream repositories. The configuration is defined in [`.gitcrossref`](./.gitcrossref).

### Syncing Files

You need to have `git-crossref` installed locally:

```bash
pip install git-crossref
```

To update synchronized files from upstream repositories:

```bash
git-crossref sync
```

This command will fetch the latest versions of files specified in the configuration and apply any defined transformations.

### Updating the Configuration

To modify which files are synchronized or to update upstream versions:

1. Edit the [`.gitcrossref`](./.gitcrossref) file
2. Update the `version` field to point to a specific commit hash or branch
3. Add or remove files in the `files` section as needed
4. Run `git-crossref sync` to apply the changes
