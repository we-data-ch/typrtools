# Decision log

The choices behind `typrtools` and why they were made. One Markdown file each, managed by
`typr decision` (the same tool and format as the TypR compiler's own log).

```bash
typr decision list --status accepted   # what is in force
typr decision show 1                   # one decision
typr decision add "Title" --tag x --doc rfcs/0000-project-idea.md
typr decision status 1 accepted --note "reviewed"
typr decision revise 1 --note "what changed and why"
typr decision supersede 1 "New title"  # reverse it, keeping the old text
typr decision check                    # format, dead document links, supersede links
```

`status` is `proposed`, `accepted`, `rejected`, `deprecated` or `superseded`. Do not rewrite the
reasoning of an accepted decision after the fact: revise or supersede it. A change to the public
API of the package goes through an RFC in `rfcs/` first; use this log for the choices an RFC does
not cover.
