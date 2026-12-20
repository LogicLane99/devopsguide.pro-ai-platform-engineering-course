# Contributing

Thanks for helping improve this course.

1. Open an issue or discussion with the video and slide number if relevant.
2. Fork the repository and create a focused branch.
3. Keep examples CPU-compatible unless explicitly marked optional/GPU.
4. Run `make lint` and the relevant `make verify LESSON=13` (substitute the lesson).
5. Include what was tested, exact versions, and relevant redacted logs.
6. Update [deck discrepancies](docs/DECK_DISCREPANCIES.md) when release behavior changes a slide.

Use Conventional Commits, for example `fix(serving): correct startup probe`.
Do not add secrets, cloud resources with uncontrolled costs, or fabricated test output.
Do not run chaos experiments outside the named disposable lab cluster.

Changes to platform code need platform review. Changes to team files need team review.
Changes to deck content must match verified code. Public distribution of source slide
assets is handled separately from the MIT code repository.
