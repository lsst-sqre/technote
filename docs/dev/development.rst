#################
Development guide
#################

This page provides procedures and guidelines for developing and contributing to technote.

Scope of contributions
======================

technote is an open source package, meaning that you can contribute to technote itself, or fork technote for your own purposes.

Since technote is intended for internal use by Rubin Observatory, community contributions can only be accepted if they align with Rubin Observatory's aims.
For that reason, it's a good idea to propose changes with a `new GitHub issue`_ before investing time in making a pull request.

technote is developed by the Rubin Observatory SQuaRE team.

.. _new GitHub issue: https://github.com/lsst-sqre/technote/issues/new

.. _dev-environment:

Setting up a local development environment
==========================================

Technote is a Python package, with Node.js involved for bundling web assets.

Python set up
-------------

Technote's development environment is managed with uv, so install uv first.
Then clone or fork the repository and initialize the project:

.. code-block:: sh

   git clone https://github.com/lsst-sqre/technote.git
   cd technote
   make init

This init step does three things:

1. Creates a virtual environment in :file:`.venv` and installs technote into it in editable mode, with the ``dev``, ``lint``, and ``tox`` dependency groups at the versions pinned in :file:`uv.lock` (see :ref:`dev-dependencies`).
2. Installs the hooks in :file:`.pre-commit-config.yaml` as Git hooks, with prek (see :ref:`pre-commit-hooks`).
3. Removes any existing tox environments.

Run a command in that environment with ``uv run``, for example ``uv run pytest``, or activate the environment with ``source .venv/bin/activate``.

Node.js set up
--------------

The Node.js version used by this project is intended to be built with a Node.js version that's encoded in the ``.nvmrc`` file.
To adopt this node version, we recommend `installing and using the node version manager <https://github.com/nvm-sh/nvm>`__.

Then you can use the preferred node version by running ``nvm`` from the project root:

.. code-block:: sh

   nvm use

Install the JavaScript packages:

.. code-block:: sh

   npm install

Compile the dependencies:

.. code-block:: sh

   npm run build

.. _pre-commit-hooks:

Linting and formatting hooks
============================

The hooks in :file:`.pre-commit-config.yaml` ensure that files are valid and properly formatted.
prek runs them.
prek is a replacement for pre-commit that reads the same configuration file, and it is installed from :file:`uv.lock` through the ``lint`` dependency group.
The :command:`make init` command installs the hooks as Git hooks on :ref:`set up <dev-environment>`, so they run on each commit.
Some hooks automatically reformat code:

``ruff``
    Lints and formats Python code, and sorts the imports in Python modules.

``blacken-docs``
    Automatically formats Python code in reStructuredText documentation and docstrings.

``prettier``
    Formats JavaScript, CSS, and YAML.

When these hooks fail, your Git commit will be aborted.
To proceed, stage the new modifications and proceed with your Git commit.

To run every hook on all files, as the :guilabel:`lint` job in GitHub Actions does, run the ``lint`` tox environment:

.. code-block:: sh

   uv run --only-group=tox tox run -e lint

.. _dev-run-tests:

Running tests
=============

To test the library, run tox_, which tests the library the same way that the CI workflow does:

.. code-block:: sh

   uv run --only-group=tox tox run

This command installs tox and its tox-uv plugin at the versions pinned in :file:`uv.lock`, and tox-uv creates each tox environment from :file:`uv.lock` as well.
A test run therefore uses the same versions of the dependencies on your computer and in GitHub Actions.
After :command:`make init`, tox is also installed in :file:`.venv`, so ``uv run tox run`` does the same.

To see a listing of test environments, run:

.. code-block:: sh

   uv run --only-group=tox tox list

To run a single environment, name it with ``-e``:

.. code-block:: sh

   uv run --only-group=tox tox run -e py

To run a specific test or list of tests, you can add test file names (and any other pytest_ options) after ``--`` when executing the ``py`` tox environment.

The tox environments run on the Python version of the environment that runs tox.
To test with another Python version, set ``UV_PYTHON``, as the GitHub Actions workflow does for its test matrix:

.. code-block:: sh

   UV_PYTHON=3.11 uv run --only-group=tox tox run -e py

Building the demo technote
==========================

The demo technote, located in the ``demo`` directory of the repository, is used for getting feedback on how technotes build and look.

To build the demo site, use tox:

.. code-block:: sh

   uv run --only-group=tox tox run -e demo

The output technote site is located at :file:`./demo/_built/html/index.html`.

Compiling CSS and JS
====================

The editable JS and CSS sources are located in the ``assets`` directory.
Webpack compiles these assets into the :file:`/src/technote/theme/static` directory, which is included in the Python package (but excluded from the Git repository).

To run webpack:

.. code-block:: sh

   npm run build

.. _dev-build-docs:

Building documentation
======================

Documentation is built with Sphinx_, sourced from the :file:`docs` directory:

.. code-block:: sh

   uv run --only-group=tox tox run -e docs

The built documentation is located in the :file:`docs/_build/html` directory.
The documentation build needs Python 3.12 or later, and includes the demo technote, so run the ``demo`` environment first.

.. _dev-dependencies:

Managing dependencies
=====================

The packages that technote needs at runtime are the ``dependencies`` in :file:`pyproject.toml`.
The packages for developing technote are dependency groups in the same file:

.. list-table::
   :header-rows: 1

   * - Group
     - Contents
   * - ``dev``
     - The local development environment: the ``test`` and ``typing`` groups, and scriv.
   * - ``test``
     - pytest, coverage, and the libraries the tests use (the ``py`` and ``coverage-report`` tox environments).
   * - ``typing``
     - mypy and type stubs (the ``typing`` tox environment).
   * - ``docs``
     - Documenteer and the Sphinx extensions for this documentation (the ``docs`` and ``docs-linkcheck`` tox environments).
       This group needs Python 3.12 or later.
   * - ``lint``
     - prek, which runs the hooks in :file:`.pre-commit-config.yaml` (the ``lint`` tox environment), and uv itself.
   * - ``tox``
     - tox and tox-uv.
   * - ``build``
     - The tools that build the package (see :ref:`dev-packaging`).
   * - ``packaging``
     - The tools that check the built package (see :ref:`dev-packaging`).

:file:`uv.lock` pins the version, with hashes, of every package in these groups and of technote's own dependencies.
The tox environments and the GitHub Actions workflows install from :file:`uv.lock`, so a dependency changes version only through a commit that changes that file.
The uv release that :file:`uv.lock` pins, through the ``lint`` group, is also the release that the GitHub Actions workflows install.

To add or change a dependency, edit :file:`pyproject.toml`, run ``uv lock``, and commit both files.
Without other options, ``uv lock`` changes only the pins that the edit requires.

.. _dev-update-dependencies:

Updating dependencies
---------------------

To update every package in :file:`uv.lock`, and the hooks in :file:`.pre-commit-config.yaml` as well, run:

.. code-block:: sh

   make update-deps

:command:`make update` does the same and then re-installs your development environment.

:command:`make update-deps` takes the newest release that is at least seven days old.
This is the same wait as the Dependabot cooldown.
The packages that Rubin Observatory publishes are exempt from the wait, so the target takes a new release of them right away.
The ``UV_COOLDOWN_EXEMPT`` variable in the :file:`Makefile` lists them, which at present is documenteer.
To exempt another package for good, add its name to that variable, with a space between names.
To exempt a package for a short time, see :ref:`dev-update-wait-exemption`.

Dependabot also opens monthly pull requests.
Each of them picks up a release once it is seven days old:

- The ``uv`` update changes :file:`uv.lock`, and :file:`pyproject.toml` where a new release needs it.
  It covers the dependencies named in :file:`pyproject.toml`, which include the build tools, the package check tools, prek and uv.
  It does not cover a package that is only in :file:`uv.lock`.
  Such a package moves with ``make update-deps`` or with a Dependabot security update, which does not wait seven days.
- The ``pre-commit`` update changes the hooks in :file:`.pre-commit-config.yaml` (see :ref:`dev-update-hooks`).
- The ``github-actions`` and ``npm`` updates change the actions that the workflows use and the JavaScript packages.

.. _dev-update-wait-exemption:

When the wait blocks a release you need
---------------------------------------

:command:`make update-deps` cannot take a release that is less than seven days old unless the package is exempt.
You see that in two ways:

- :file:`pyproject.toml` requires such a release, because you or a Dependabot security update raised a requirement.
  :command:`make update-deps` stops with "No solution found" until the release is seven days old.
- :file:`uv.lock` holds such a release and :file:`pyproject.toml` does not require it, for example after a Dependabot security update of a package that only :file:`uv.lock` names.
  :command:`make update-deps` moves the package back to an older release.

In the second case, you can take the newer release again for one run of the target.
Run this after it:

.. code-block:: sh

   uv lock --upgrade-package <name>

To keep the release in every run, exempt the package for now and pin it, in one commit:

1. In the :file:`Makefile`, below the ``UV_COOLDOWN_EXEMPT`` list:

   .. code-block:: make

      # Temporary: example-package 1.2.3 (released 2027-01-05).
      # Remove with its constraint in pyproject.toml after 2027-01-12:
      # https://github.com/lsst-sqre/technote/issues/<number>
      UV_COOLDOWN_EXEMPT += example-package

2. In :file:`pyproject.toml`, in a new ``[tool.uv]`` table above the ``[tool.uv.dependency-groups]`` table:

   .. code-block:: toml

      [tool.uv]
      # Temporary: see UV_COOLDOWN_EXEMPT in the Makefile.
      constraint-dependencies = ["example-package==1.2.3"]

   The pin is needed.
   An exempt package gets its newest release with no wait, so without the pin a later :command:`make update-deps` could take a release that is newer than the one you checked.

3. Run ``uv lock`` and commit :file:`uv.lock` with the two files.
   :file:`uv.lock` records the constraint, and ``uv lock --check`` and ``uv sync --locked`` fail until it does.

4. Open an issue to remove both, and link it in the :file:`Makefile` comment.

When the release is seven days old, delete the ``+=`` line and the ``[tool.uv]`` table with the constraint, and run :command:`make update-deps`.

.. _dev-update-hooks:

Updating the hooks
------------------

Each hook repository in :file:`.pre-commit-config.yaml` is pinned to a commit, and a comment names the tag of that commit:

.. code-block:: yaml

   - repo: https://github.com/pre-commit/pre-commit-hooks
     rev: 2c9f875913ee60ca25ce70243dc24d5b6415598c # frozen: v4.6.0

A tag can be moved to another commit, and a commit cannot change.
A pinned hook still installs its tool from PyPI or npm, so the pin covers the hook repository only.

:command:`make update-deps` updates the hooks with ``prek autoupdate --freeze --cooldown-days 7``.
It moves each hook repository to its newest tag that is at least seven days old, and writes the commit and the comment together.
Always pass ``--freeze`` to ``prek autoupdate``: without it, prek replaces the commits with tags.

The target also passes the tag patterns in the ``PREK_EXCLUDE_TAGS`` variable of the :file:`Makefile` as ``--exclude-tag`` options, so that a hook does not move to a pre-release tag.
Without those options, ``prek autoupdate`` takes a pre-release when it is the newest tag.
For the prettier hook that is a 4.0 alpha at present, which the comment in :file:`.pre-commit-config.yaml` says not to use.
If a hook repository names its pre-releases in another way, add a pattern for them to the variable.

The Dependabot ``pre-commit`` update changes the commit and the comment in the same way, once a release is seven days old.
It also updates the versions in ``additional_dependencies``, such as the Black version that blacken-docs uses, which ``prek autoupdate`` leaves alone.
Dependabot has no security updates for the hooks, only this monthly update.

The prettier hook formats :file:`.pre-commit-config.yaml`, so one space comes before each ``frozen`` comment.
prek and Dependabot keep that spacing when they update a pin.

Periodic CI
-----------

The scheduled "Periodic CI" workflow is the exception to the pins: each week it runs the tests and the documentation build with the newest release of every dependency, to give early notice of an incompatible release.

.. _dev-packaging:

Building and checking the package
=================================

The ``packaging`` tox environment builds the sdist and wheel and checks them, in the same way as the :guilabel:`Test packaging` job in GitHub Actions, which builds the package that a release uploads to PyPI:

.. code-block:: sh

   npm run build
   uv run --only-group=tox tox run -e packaging

Run webpack first, so that the package includes the CSS and JavaScript.
The environment then:

1. Builds the sdist and wheel into the :file:`dist` directory with ``uv build``, which accepts only the build tools pinned in :file:`uv.lock`.
2. Runs check-wheel-contents on the wheel.
3. Runs ``twine check --strict`` on the sdist and wheel, which checks that PyPI can accept the metadata and render the README.

The build tools are the ``requires`` list of the ``[build-system]`` table in :file:`pyproject.toml`.
The ``build`` dependency group repeats that list, so that :file:`uv.lock` pins the build tools, and the packages they depend on, with hashes.
The build fails if it needs a package that isn't pinned through the ``build`` group, or if the hash of a downloaded package differs from the pinned one.
**Keep the** ``build`` **group the same as** ``build-system.requires``: when you change one, change the other and run ``uv lock``.
The pins of the build tools are updated with the rest of :file:`uv.lock`, as described in :ref:`dev-dependencies`.
The "Periodic CI" workflow builds the package with the newest releases of the build tools instead, to give early notice when one of them breaks the build.

The build sets ``SOURCE_DATE_EPOCH`` to the date of the last commit, so two builds of the same commit with the same build tools produce an identical wheel.
You can therefore compare the SHA-256 of a wheel you build from a clean checkout with the wheel in the ``dist`` artifact of the workflow run for the same commit.
The sdist differs from build to build.

If check-wheel-contents reports something that is intended, configure the check in a ``[tool.check-wheel-contents]`` table in :file:`pyproject.toml` with a comment that gives the reason, rather than disabling it.

.. _dev-change-log:

Updating the change log
=======================

Each pull request should update the change log (:file:`CHANGELOG.md`).
Add a description of new features and fixes as list items under a section at the top of the change log called "Unreleased:"

.. code-block:: md

   ## Unreleased

   - Description of the feature or fix.

If the next version is known (because Technotes's main branch is being prepared for a new major or minor version), the section may contain that version information:

.. code-block:: md

   ## X.Y.0 (unreleased)

   - Description of the feature or fix.

If the exact version and release date is known (:doc:`because a release is being prepared <release>`), the section header is formatted as:

.. code-block:: md

   ## X.Y.0 (YYYY-MM-DD)

   - Description of the feature or fix.

.. _style-guide:

Style guide
===========

Code
----

- The code style follows :pep:`8`, though in practice lean on Black and isort to format the code for you.

- Use :pep:`484` type annotations.
  The ``typing`` tox environment, which runs mypy_, ensures that the project's types are consistent.

- Write tests for Pytest_.

Documentation
-------------

- Follow the `LSST DM User Documentation Style Guide`_, which is primarily based on the `Google Developer Style Guide`_.

- Document the Python API with numpydoc-formatted docstrings.
  See the `LSST DM Docstring Style Guide`_.

- Follow the `LSST DM ReStructuredTextStyle Guide`_.
  In particular, ensure that prose is written **one-sentence-per-line** for better Git diffs.

.. _`LSST DM User Documentation Style Guide`: https://developer.lsst.io/user-docs/index.html
.. _`Google Developer Style Guide`: https://developers.google.com/style/
.. _`LSST DM Docstring Style Guide`: https://developer.lsst.io/python/style.html
.. _`LSST DM ReStructuredTextStyle Guide`: https://developer.lsst.io/restructuredtext/style.html
