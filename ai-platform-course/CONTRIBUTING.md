# Contributing

Thanks for helping improve this course.

1. Open an issue or discussion with the lesson number and relevant file.
2. Fork the repository and create a focused branch.
3. Keep examples CPU-compatible unless explicitly marked optional/GPU.
4. Run `make lint` and the relevant `make verify LESSON=13` (substitute the lesson).
5. Include what was tested, exact versions, and relevant redacted logs.
6. Update the affected lesson guide when release behavior or course examples change.

Use Conventional Commits, for example `fix(serving): correct startup probe`.
Do not add secrets, cloud resources with uncontrolled costs, or fabricated test output.
Do not run chaos experiments outside the named disposable lab cluster.

Changes to platform code need platform review. Changes to team files need team review.
