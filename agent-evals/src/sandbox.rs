//! Linux filesystem namespace for eval agent processes and their descendants.

use crate::{ScenarioResult, Tools};
use ix_trace_rs::implements;
use std::fs;
use std::os::unix::fs::symlink;
use std::path::{Path, PathBuf};
use std::process::Command;

const BWRAP: &str = "/usr/bin/bwrap";

/// Build the fail-closed bubblewrap command for one eval agent process.
#[implements("FR-001-AC-6")]
pub(crate) fn command(
    agent: &Path,
    agent_args: &[std::ffi::OsString],
    workspace: &Path,
    home: &Path,
    runtime: &[PathBuf],
) -> ScenarioResult<Command> {
    command_with_bwrap(
        Path::new(BWRAP),
        agent,
        agent_args,
        workspace,
        home,
        runtime,
    )
}

fn command_with_bwrap(
    bwrap: &Path,
    agent: &Path,
    agent_args: &[std::ffi::OsString],
    workspace: &Path,
    home: &Path,
    runtime: &[PathBuf],
) -> ScenarioResult<Command> {
    if !bwrap.is_file() {
        return Err("harness-error: Linux bwrap is unavailable; refusing unsandboxed agent".into());
    }
    let workspace = workspace.canonicalize()?;
    let home = home.canonicalize()?;
    let workspace_root = home
        .parent()
        .ok_or("private eval home has no run root")?
        .join("work");
    if !workspace.starts_with(&workspace_root) || workspace == workspace_root {
        return Err("harness-error: refusing sandbox workspace outside this run".into());
    }

    let mut command = Command::new(bwrap);
    command
        .arg("--die-with-parent")
        .arg("--unshare-pid")
        .arg("--tmpfs")
        .arg("/");
    add_system_runtime(&mut command)?;
    command
        .arg("--tmpfs")
        .arg("/tmp")
        .arg("--tmpfs")
        .arg("/var")
        .arg("--tmpfs")
        .arg("/run")
        .arg("--dev")
        .arg("/dev")
        .arg("--proc")
        .arg("/proc");

    let mut mounts = runtime.to_vec();
    mounts.push(workspace.clone());
    mounts.push(home.clone());
    mounts.sort();
    mounts.dedup();
    for mount in mounts {
        let canonical = mount.canonicalize()?;
        let target = canonical.as_os_str();
        command.arg("--ro-bind").arg(&canonical).arg(target);
    }
    command
        .arg("--bind")
        .arg(&workspace)
        .arg(&workspace)
        .arg("--bind")
        .arg(&home)
        .arg(&home)
        .arg("--chdir")
        .arg(&workspace);

    let path = sandbox_path(runtime)?;
    let temporary = home.join("tmp");
    command
        .env_clear()
        .env("HOME", &home)
        .env("TMPDIR", &temporary)
        .env("PATH", &path);
    for name in [
        "OPENAI_API_KEY",
        "ANTHROPIC_API_KEY",
        "CLAUDE_CODE_OAUTH_TOKEN",
        "HTTP_PROXY",
        "HTTPS_PROXY",
        "NO_PROXY",
        "LANG",
        "LC_ALL",
        "LC_CTYPE",
        "TERM",
    ] {
        if let Some(value) = std::env::var_os(name) {
            command.env(name, value);
        }
    }
    for (kind, directory) in [
        ("CONFIG", "config"),
        ("DATA", "data"),
        ("STATE", "state"),
        ("CACHE", "cache"),
    ] {
        command.env(format!("XDG_{kind}_HOME"), home.join(directory));
    }
    command.arg("--").arg(agent).args(agent_args);
    Ok(command)
}

fn add_system_runtime(command: &mut Command) -> ScenarioResult<()> {
    command.arg("--dir").arg("/usr");
    for path in [
        "/usr/bin",
        "/usr/sbin",
        "/usr/lib",
        "/usr/lib64",
        "/usr/share",
    ] {
        if Path::new(path).exists() {
            command.arg("--ro-bind").arg(path).arg(path);
        }
    }
    command.arg("--dir").arg("/etc");
    for path in [
        "/etc/ld.so.cache",
        "/etc/hosts",
        "/etc/group",
        "/etc/passwd",
        "/etc/nsswitch.conf",
        "/etc/resolv.conf",
        "/etc/ssl",
    ] {
        if Path::new(path).exists() {
            command.arg("--ro-bind").arg(path).arg(path);
        }
    }
    for alias in ["/bin", "/sbin", "/lib", "/lib64"] {
        if Path::new(alias).is_symlink() {
            let target = fs::canonicalize(alias)?;
            if !["/usr/bin", "/usr/sbin", "/usr/lib", "/usr/lib64"]
                .iter()
                .any(|root| target.starts_with(root))
            {
                return Err(format!(
                    "system runtime alias {alias} points outside the mounted runtime"
                )
                .into());
            }
            let target = target
                .strip_prefix("/")
                .map_err(|_| "system runtime alias escaped the sandbox root")?;
            command.arg("--symlink").arg(target).arg(alias);
        } else if Path::new(alias).exists() {
            command.arg("--ro-bind").arg(alias).arg(alias);
        }
    }
    Ok(())
}

fn sandbox_path(runtime: &[PathBuf]) -> ScenarioResult<std::ffi::OsString> {
    let mut paths = runtime
        .iter()
        .filter_map(|path| path.parent().map(Path::to_path_buf))
        .collect::<Vec<_>>();
    paths.extend([PathBuf::from("/usr/bin"), PathBuf::from("/bin")]);
    paths.sort();
    paths.dedup();
    Ok(std::env::join_paths(paths)?)
}

/// Start one agent under the filesystem boundary. Setup errors are returned
/// before the requested agent executable can run.
#[implements("FR-001-AC-6")]
pub(crate) fn run(
    agent: &Path,
    agent_args: &[std::ffi::OsString],
    workspace: &Path,
    home: &Path,
    runtime: &[PathBuf],
) -> ScenarioResult<i32> {
    let status = command(agent, agent_args, workspace, home, runtime)?.status()?;
    Ok(status.code().unwrap_or(128))
}

/// Install per-run command shims at the front of the SDK's agent PATH.
#[implements("FR-001-AC-6")]
pub(crate) fn prepare_agent_shims() -> ScenarioResult<PathBuf> {
    if !Path::new(BWRAP).is_file() {
        return Err("harness-error: Linux bwrap is unavailable; refusing unsandboxed agent".into());
    }
    let home = PathBuf::from(std::env::var_os("FSL_EVAL_HOME").ok_or("private eval home missing")?);
    let root = home.parent().ok_or("private eval home has no run root")?;
    let directory = root.join("agent-bin");
    fs::create_dir_all(&directory)?;
    fs::create_dir_all(home.join("tmp"))?;
    for child in ["config", "data", "state", "cache"] {
        fs::create_dir_all(home.join(child))?;
    }
    let current = std::env::current_exe()?;
    for name in ["codex", "claude"] {
        let link = directory.join(name);
        if link.exists() {
            fs::remove_file(&link)?;
        }
        symlink(&current, link)?;
    }
    Ok(directory)
}

/// Re-enter the host binary through a per-agent shim and start the real CLI
/// under bwrap. The shim itself remains outside the namespace.
/// Dispatch the executable shim used by the eval runner's agent command PATH.
#[implements("FR-001-AC-6")]
pub fn dispatch_shim(args: &[std::ffi::OsString]) -> ScenarioResult<Option<i32>> {
    let Some(name) = std::env::args_os().next() else {
        return Ok(None);
    };
    let argv0 = PathBuf::from(name);
    let Some(agent_name) = argv0
        .file_name()
        .and_then(|name| name.to_str())
        .filter(|name| matches!(*name, "codex" | "claude"))
    else {
        return Ok(None);
    };
    let agent = resolve_agent(agent_name)?;
    let workspace = std::env::current_dir()?;
    let home = PathBuf::from(std::env::var_os("FSL_EVAL_HOME").ok_or("private eval home missing")?);
    let tools = Tools::from_environment()?;
    let mut runtime = vec![tools.fsl.clone(), tools.quire.clone(), tools.quoin.clone()];
    let node = resolve_executable("node")?;
    runtime.push(node);
    runtime.extend(agent_runtime(&agent)?);
    runtime.extend(tool_runtime(&[&tools.fsl, &tools.quire, &tools.quoin])?);
    runtime.sort();
    runtime.dedup();
    Ok(Some(run(&agent, args, &workspace, &home, &runtime)?))
}

fn resolve_executable(name: &str) -> ScenarioResult<PathBuf> {
    let path = std::env::var_os("PATH").ok_or("agent PATH is missing")?;
    std::env::split_paths(&path)
        .map(|directory| directory.join(name))
        .find(|candidate| candidate.is_file())
        .map(|path| path.canonicalize().unwrap_or(path))
        .ok_or_else(|| {
            format!("harness-error: required runtime executable {name} is unavailable").into()
        })
}

fn resolve_agent(name: &str) -> ScenarioResult<PathBuf> {
    let current = std::env::current_exe()?.canonicalize()?;
    let path = std::env::var_os("PATH").ok_or("agent PATH is missing")?;
    for candidate in std::env::split_paths(&path).map(|directory| directory.join(name)) {
        if !candidate.is_file() {
            continue;
        }
        let canonical = candidate.canonicalize().unwrap_or(candidate.clone());
        if canonical == current {
            continue;
        }
        if name == "codex"
            && candidate.starts_with(
                std::env::var_os("HOME")
                    .map(PathBuf::from)
                    .unwrap_or_default()
                    .join(".local/bin"),
            )
            && fs::read(&candidate).is_ok_and(|bytes| bytes.starts_with(b"#!/usr/bin/env python"))
        {
            continue;
        }
        return Ok(canonical);
    }
    Err(format!("harness-error: real {name} CLI is unavailable; refusing unsandboxed agent").into())
}

fn package_root(executable: &Path) -> Option<PathBuf> {
    executable
        .ancestors()
        .find(|directory| directory.join("package.json").is_file())
        .map(Path::to_path_buf)
}

fn agent_runtime(agent: &Path) -> ScenarioResult<Vec<PathBuf>> {
    let mut runtime = Vec::new();
    if let Some(root) = package_root(agent) {
        runtime.push(root.clone());
        runtime.extend(
            root.ancestors()
                .filter(|path| path.file_name().is_some_and(|n| n == "node_modules"))
                .map(Path::to_path_buf),
        );
        if let Some(platform) = root
            .parent()
            .map(|parent| parent.join("codex-linux-x64"))
            .filter(|path| path.exists())
        {
            runtime.push(platform);
        }
    } else {
        runtime.push(
            agent
                .parent()
                .ok_or("agent executable has no parent")?
                .to_owned(),
        );
    }
    Ok(runtime)
}

fn tool_runtime(tools: &[&PathBuf]) -> ScenarioResult<Vec<PathBuf>> {
    let mut runtime = Vec::new();
    for tool in tools {
        if let Some(root) = package_root(tool) {
            runtime.push(root.clone());
            runtime.extend(
                root.ancestors()
                    .filter(|path| path.file_name().is_some_and(|n| n == "node_modules"))
                    .map(Path::to_path_buf),
            );
        }
    }
    Ok(runtime)
}

#[cfg(test)]
mod tests {
    use super::*;
    use ix_trace_rs::trace;
    use std::fs;
    use tempfile::tempdir;

    #[test]
    #[trace("FR-001-AC-6")]
    fn child_processes_read_only_run_mounts_and_not_host_sentinels() -> ScenarioResult<()> {
        let root = tempdir()?;
        let run_root = root.path().join("run");
        let home = run_root.join("home");
        let workspace = run_root.join("work/sample");
        let host = root.path().join("host");
        let runtime = host.join("runtime");
        fs::create_dir_all(&home)?;
        fs::create_dir_all(&workspace)?;
        fs::create_dir_all(&runtime)?;
        fs::write(workspace.join("allowed"), "workspace-visible")?;
        fs::write(home.join("private"), "private-home-visible")?;
        fs::write(runtime.join("tool-runtime"), "declared-runtime-visible")?;
        let mut sentinels = Vec::new();
        for path in [
            host.join("source-checkout/README.md"),
            host.join("evaluator/src/lib.rs"),
            host.join("reference-fixtures/answer.json"),
            host.join("operator-home/.ssh/id"),
            run_root.join("work/other/answer.json"),
        ] {
            fs::create_dir_all(path.parent().ok_or("sentinel has no parent")?)?;
            fs::write(&path, "host-secret")?;
            sentinels.push(path);
        }

        let read_workspace = run(
            Path::new("/bin/sh"),
            &[
                "-c".into(),
                format!(
                    "test \"$(cat allowed)\" = workspace-visible && test \"$(cat \"$HOME/private\")\" = private-home-visible && test \"$(cat '{}/tool-runtime')\" = declared-runtime-visible && test ! -e /usr/src && /usr/bin/true",
                    runtime.display()
                )
                .into(),
            ],
            &workspace,
            &home,
            std::slice::from_ref(&runtime),
        )?;
        assert_eq!(read_workspace, 0);

        for sentinel in sentinels {
            let read_host = run(
                Path::new("/bin/sh"),
                &[
                    "-c".into(),
                    format!("p='{}'; eval \"cat $p\"", sentinel.display()).into(),
                ],
                &workspace,
                &home,
                &[],
            )?;
            assert_ne!(read_host, 0, "host sentinel was readable: {sentinel:?}");
        }
        Ok(())
    }

    #[test]
    #[trace("FR-001-AC-6")]
    fn unavailable_namespace_fails_before_starting_the_agent() -> ScenarioResult<()> {
        let root = tempdir()?;
        let home = root.path().join("home");
        let workspace = root.path().join("work/sample");
        fs::create_dir_all(&home)?;
        fs::create_dir_all(&workspace)?;
        let result = command_with_bwrap(
            Path::new("/missing/bwrap"),
            Path::new("/bin/sh"),
            &["-c".into(), "touch agent-started".into()],
            &workspace,
            &home,
            &[],
        );
        assert!(result.is_err());
        assert!(!workspace.join("agent-started").exists());
        Ok(())
    }
}
