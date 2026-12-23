# Lens: load

Do the instructions actually reach the agent?

- Shadowed files and precedence traps for the harnesses in use (verify current loading rules, don't assume).
- Broken imports, invalid frontmatter, scoped-rule globs that match nothing.
- Shims or duplicate root files that drift apart.
- Total startup lines (root + imports + always-on rules); flag over ~200.
