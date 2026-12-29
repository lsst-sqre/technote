#################
Release procedure
#################

This page gives an overview of how technote releases are made.
This information is only useful for maintainers.

technote's releases are largely automated through GitHub Actions (see the `ci.yaml`_ workflow file for details).
When a GitHub release is published for a semantic version tag, `technote is released to PyPI`_ with that version.
The upload to PyPI waits for a maintainer to approve it (see :ref:`release-approve-pypi`).
Similarly, documentation is built and pushed for each version (see https://technote.lsst.io/v).

.. _`technote is released to PyPI`: https://pypi.org/project/technote/
.. _`ci.yaml`: https://github.com/lsst-sqre/technote/blob/main/.github/workflows/ci.yaml

.. _regular-release:

Regular releases
================

Regular releases happen from the ``main`` branch after changes have been merged.
From the ``main`` branch you can release a new major version (``X.0.0``), a new minor version of the current major version (``X.Y.0``), or a new patch of the current major-minor version (``X.Y.Z``).
See :ref:`backport-release` to patch an earlier major-minor version.

Release tags are semantic version identifiers following the :pep:`440` specification.

1. Change log and documentation
-------------------------------

Each PR should include updates to the change log.
If the change log or documentation needs additional updates, now is the time to make those changes through the regular branch-and-PR development method against the ``main`` branch.

In particular, replace the "Unreleased" section headline with the semantic version and date.
See :ref:`dev-change-log` in the *Developer guide* for details.

2. GitHub release and tag
-------------------------

Use `GitHub's Release feature <https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository>`__ to create releases and their corresponding Git tags.

1. Specify a tag from the appropriate branch (typically ``main``).
   This tag's name is :pep:`440` and is usually formatted at ``X.Y.Z`` (without a ``v`` prefix).

2. For the release name, repeat the version string.

3. Fill in the release notes, copied from the release notes.
   You can use GitHub's change log feature to additionally generate a list of PRs included in the release.

The tag **must** follow the :pep:`440` specification since technote uses setuptools_scm_ to set version metadata based on Git tags.
In particular, **don't** prefix the tag with ``v``.

.. _setuptools_scm: https://github.com/pypa/setuptools_scm

Version tags are protected: once a version tag is pushed, it can't be moved or deleted.
Check that the tag is on the right commit before publishing the release.
If a version tag is pushed by mistake, the remedy is to release the next version.

Before publishing, also check that the `ci.yaml`_ workflow passed for the commit that you are tagging, including its :guilabel:`Test packaging` job.
That job builds the package with the build tools pinned in :file:`uv.lock` and checks it, and the release runs the same job again (see :ref:`dev-packaging`).

Publishing the GitHub release starts the `ci.yaml`_ GitHub Actions workflow, which uploads the new release to PyPI and documentation to https://technote.lsst.io.
Releases are immutable: once the release is published, its tag and assets can't be changed.
The release's title and notes can still be edited.

.. _release-approve-pypi:

3. Approve the PyPI upload
--------------------------

The :guilabel:`Upload release to PyPI` job of the `ci.yaml`_ workflow runs in the ``pypi`` environment, which requires approval from one of the environment's reviewers.
The job uploads the package that the :guilabel:`Test packaging` job built in the same workflow run.
:guilabel:`Test packaging` builds the sdist and wheel and then checks them with check-wheel-contents and ``twine check --strict``.
If the build or one of the checks fails, the upload job doesn't start and nothing is uploaded to PyPI.
Because the published release and its tag can't be changed, the remedy is to fix the problem on ``main`` and release the next version.

Open the workflow run for the release, select :guilabel:`Review deployments`, and approve the deployment to ``pypi``.
The ``pypi`` environment only accepts deployments from version tags.

.. _backport-release:

Backport releases
=================

The regular release procedure works from the main line of development on the ``main`` Git branch.
To create a release that patches an earlier major or minor version, you need to release from a **release branch.**

Creating a release branch
-------------------------

Release branches are named after the major and minor components of the version string: ``X.Y``.
If the release branch doesn't already exist, check out the latest patch for that major-minor version:

.. code-block:: sh

   git checkout X.Y.Z
   git checkout -b X.Y
   git push -u

Developing on a release branch
------------------------------

Once a release branch exists, it becomes the "main" branch for patches of that major-minor version.
Pull requests should be based on, and merged into, the release branch.

If the development on the release branch is a backport of commits on the ``main`` branch, use ``git cherry-pick`` to copy those commits into a new pull request against the release branch.

Releasing from a release branch
-------------------------------

Releases from a release branch are equivalent to :ref:`regular releases <regular-release>`, except that the release branch takes the role of the ``main`` branch.
