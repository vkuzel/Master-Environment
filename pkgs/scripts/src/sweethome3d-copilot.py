#!/usr/bin/env python3

import grp
import os
import subprocess
import sys
import tempfile
import textwrap
from contextlib import contextmanager
from importlib import metadata


class CopilotRunner:

    def run(self):
        cwd = os.getcwd()
        read_write = True

        available_python_packages = ",".join(
            name for dist in metadata.distributions()
            if (name := dist.metadata.get('Name'))
        )
        instructions = textwrap.dedent(f"""
        - This is a Copilot CLI session primarily used for controlling Sweet
          Home 3D via its MCP server, to design a house plan.
        - Assume a NixOS environment.
        - Do not install new software via nix-env, PIP or any other way. Use
          `nix shell nixpkgs#<pkg>` for one-off tools only.
        - Do not commit changes.
        - These Python packages are installed: {available_python_packages}
        """)

        with self._create_instructions_file(instructions) as instructions_file:
            home = os.path.expanduser("~")
            copilot_dir = os.path.join(home, ".copilot")
            copilot_cache_dir = os.path.join(home, ".cache/copilot")
            microsoft_dev_tools_dir = os.path.join(home, ".cache/Microsoft/DeveloperTools")
            env = os.environ.copy()

            os.makedirs(copilot_cache_dir, exist_ok=True)
            os.makedirs(microsoft_dev_tools_dir, exist_ok=True)

            mcp_config = (
                '{"mcpServers":{"sweethome3d":{"type":"http",'
                '"url":"http://127.0.0.1:9877/mcp"}}}'
            )
            args = [
                "bwrap",
                # Reset the sandbox, but keep the host network namespace so the
                # MCP server on the host loopback remains reachable.
                "--unshare-all",
                "--share-net",
                "--die-with-parent",

                # basic system
                "--dev", "/dev",
                "--proc", "/proc",
                "--tmpfs", "/tmp",
                "--ro-bind", "/run", "/run",
                "--ro-bind", "/etc", "/etc",
                "--ro-bind", "/nix/store", "/nix/store",
                # /bin/sh is the only FHS path NixOS provides.
                *self._optional_ro_binds(["/bin", "/usr", "/lib", "/lib64"]),

                # environment
                "--uid", str(os.getuid()),
                "--gid", str(grp.getgrgid(os.getgid()).gr_gid),

                "--clearenv",
                "--setenv", "HOME", home,
                # PATH is baked in by the Nix wrapper around this script, so the
                # sandbox sees exactly the store paths declared in
                # pkgs/scripts/default.nix - no `nix develop` indirection needed.
                "--setenv", "PATH", env.get("PATH", ""),
                "--setenv", "TERM", env.get("TERM", ""),
                "--setenv", "COLORTERM", env.get("COLORTERM", ""),
                "--setenv", "EDITOR", env.get("EDITOR", ""),
                "--setenv", "VISUAL", env.get("VISUAL", ""),

                "--bind", copilot_dir, copilot_dir,
                "--bind", copilot_cache_dir, copilot_cache_dir,
                "--bind", microsoft_dev_tools_dir, microsoft_dev_tools_dir,

                # instructions: https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions
                "--setenv", "COPILOT_CUSTOM_INSTRUCTIONS_DIRS", "/tmp/instructions",
                "--dir", "/tmp/instructions",
                "--dir", "/tmp/instructions/.github",
                "--dir", "/tmp/instructions/.github/instructions",
                "--ro-bind", instructions_file.name, "/tmp/instructions/.github/instructions/custom.instructions.md",

                # workspace
                ("--bind" if read_write else "--ro-bind"), cwd, cwd,

                "copilot",
                "--additional-mcp-config", mcp_config,
            ]

            result = subprocess.run(args)
            sys.exit(result.returncode)

    @staticmethod
    def _optional_ro_binds(paths: list[str]) -> list[str]:
        binds = []
        for path in paths:
            if os.path.exists(path):
                binds += ["--ro-bind", path, path]
        return binds

    @staticmethod
    @contextmanager
    def _create_instructions_file(instructions: str):
        with tempfile.NamedTemporaryFile(
                prefix="copilot-instructions-",
                suffix=".md",
                mode="w+",
        ) as instructions_file:
            instructions_file.write(instructions)
            instructions_file.flush()
            yield instructions_file


def main():
    CopilotRunner().run()


if __name__ == "__main__":
    main()
