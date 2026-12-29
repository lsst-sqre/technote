### Backwards-incompatible changes

- Technote now requires Python 3.11.5 or later; the minimum was Python 3.11.0. Soup Sieve, which Technote uses through Beautiful Soup, requires Python 3.11.5 from its 3.0.2 release on, so Python 3.11.0 through 3.11.4 could only run Technote with the older Soup Sieve 2 series, which doesn't get the fixes made in the later releases. Python 3.12 and later are unaffected.
