# Source-opt-in test controls

Release ships with BUILD_MODE = "release" in dev_only.lua. Players can deliberately change it to "dev-test" in the installed source and restart. No launcher toggle, config override or hidden console toggle. With the shipped value no test commands register.

Even after editing the source, verify standalone on a separate designated test save before each command. Never treat co-op host authority as standalone. Level, balance and company tokens are separate set commands. Use verified game methods and their bounds, no raw economy property writes. Seeded balances and test credits must not be classified as naturally generated rack tokens.

dev_only.lua implements the registration and input guard, not the live adapter. It must not be wired into ModKit as gameplay until all three game setters and both session/save checks are verified on the installed build. If a third-party catalogue specifically disallows bundled test commands, submit a build without this file rather than misrepresenting the package.
