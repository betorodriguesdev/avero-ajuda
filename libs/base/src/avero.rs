// Avero Ajuda: modified version of RustDesk 1.5.5, changed by Innova Flow on 2026-12-26.
// Same license as RustDesk (AGPL-3.0). The rules below are compiled in on purpose: there is
// no file, menu, command line or remote message that turns them off.
use crate::config::keys;
use hbb_common::config::{self, Config};
use std::io::Write;

pub const APP_NAME: &str = "Avero Ajuda";
/// Built with AVERO_ROLE=equipe only for the support team's own computers. It can call out and
/// never accepts anyone. Every other build is the church's: it accepts and never calls out.
const TEAM: bool = matches!(option_env!("AVERO_ROLE"), Some(r) if matches!(r.as_bytes(), b"equipe"));
/// Never falls back to RustDesk's public servers: without a server the app only knows itself.
const SERVER: &str = match option_env!("AVERO_SERVER") { Some(s) => s, None => "127.0.0.1" };
const SERVER_KEY: &str = match option_env!("AVERO_SERVER_KEY") { Some(s) => s, None => "" };
/// Minutes without use before the session ends by itself.
const IDLE_MINUTES: &str = "10";

/// Command line entries that install, run in background, start with the computer, set a fixed
/// password or change the settings.
const BLOCKED_ARGS: &[&str] = &[
    "--install", "--silent-install", "--after-install", "--install-service", "--service", "--tray",
    "--update", "--portable-service", "--install-idd", "--install-remote-printer", "--import-config",
    "--password", "--set-unlock-pin", "--set-id", "--config", "--option", "--assign", "--deploy",
    "--elevate", "--run-as-system",
];

pub fn blocked_arg(arg: &str) -> bool {
    BLOCKED_ARGS.iter().any(|b| arg == *b || arg.strip_prefix(b).map_or(false, |r| r.starts_with('=')))
}

/// Settings nobody can change, not even who is on the other side.
fn locked() -> Vec<(&'static str, &'static str)> {
    vec![
        (keys::OPTION_APPROVE_MODE, "click"),
        (keys::OPTION_VERIFICATION_METHOD, "use-temporary-password"),
        (keys::OPTION_TEMPORARY_PASSWORD_LENGTH, "8"),
        (config::keys::OPTION_ALLOW_NUMERNIC_ONE_TIME_PASSWORD, "Y"),
        (keys::OPTION_ALLOW_ONLY_CONN_WINDOW_OPEN, "Y"),
        (keys::OPTION_ALLOW_AUTO_DISCONNECT, "Y"),
        (keys::OPTION_AUTO_DISCONNECT_TIMEOUT, IDLE_MINUTES),
        (keys::OPTION_ALLOW_REMOTE_CONFIG_MODIFICATION, "N"),
        (keys::OPTION_ENABLE_LAN_DISCOVERY, "N"),
        (config::keys::OPTION_DIRECT_SERVER, "N"),
        (keys::OPTION_ENABLE_TRUSTED_DEVICES, "N"),
        ("allow-hide-cm", "N"),
        ("access-mode", "custom"),
        (keys::OPTION_ENABLE_FILE_TRANSFER, "N"),
        (keys::OPTION_ENABLE_CLIPBOARD, "N"),
        (keys::OPTION_ENABLE_CAMERA, "N"),
        (keys::OPTION_ENABLE_TERMINAL, "N"),
        (keys::OPTION_ENABLE_TUNNEL, "N"),
        (keys::OPTION_ENABLE_REMOTE_RESTART, "N"),
        (keys::OPTION_ENABLE_RECORD_SESSION, "N"),
        (keys::OPTION_ENABLE_BLOCK_INPUT, "N"),
        (keys::OPTION_ENABLE_PRIVACY_MODE, "N"),
        (keys::OPTION_ENABLE_REMOTE_PRINTER, "N"),
        (keys::OPTION_CUSTOM_RENDEZVOUS_SERVER, SERVER),
        (config::keys::OPTION_RELAY_SERVER, SERVER),
        (keys::OPTION_KEY, SERVER_KEY),
    ]
}

/// Runs before anything else in the app and replaces the custom client file (`custom.txt`).
pub fn apply_lock() {
    *config::APP_NAME.write().unwrap() = APP_NAME.to_owned();
    let mut s = config::OVERWRITE_SETTINGS.write().unwrap();
    for (k, v) in locked() {
        s.insert(k.to_owned(), v.to_owned());
    }
    drop(s);
    let mut b = config::BUILTIN_SETTINGS.write().unwrap();
    for (k, v) in [
        (config::keys::OPTION_DISABLE_CHANGE_PERMANENT_PASSWORD, "Y"),
        (config::keys::OPTION_DISABLE_CHANGE_ID, "Y"),
        (keys::OPTION_ALLOW_LOGON_SCREEN_PASSWORD, "N"),
        (keys::OPTION_ALLOW_DEEP_LINK_PASSWORD, "N"),
        (keys::OPTION_ALLOW_DEEP_LINK_SERVER_SETTINGS, "N"),
        (keys::OPTION_HIDE_TRAY, "Y"),
        ("main-window-always-on-top", "Y"),
    ] {
        b.insert(k.to_owned(), v.to_owned());
    }
    drop(b);
    let mut h = config::HARD_SETTINGS.write().unwrap();
    for (k, v) in [
        ("conn-type", if TEAM { "outgoing" } else { "incoming" }),
        ("disable-installation", "Y"),
        ("disable-settings", "Y"),
        ("disable-account", "Y"),
    ] {
        h.insert(k.to_owned(), v.to_owned());
    }
    // A fixed password must not exist, not even one baked in by mistake.
    h.remove("password");
    h.remove("salt");
}

/// One line per event, in a text file the church can open: who asked, who got in and when it ended.
pub fn record(event: &str, peer_id: &str, peer_name: &str, conn: i32) {
    let dir = Config::log_path();
    std::fs::create_dir_all(&dir).ok();
    if let Err(e) = record_to(&dir.join("acessos.jsonl"), event, peer_id, peer_name, conn) {
        log::error!("could not write the access record: {}", e);
    }
}

fn record_to(path: &std::path::Path, event: &str, peer_id: &str, peer_name: &str, conn: i32) -> std::io::Result<()> {
    let when = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map_or(0, |d| d.as_secs());
    // The name comes from the other computer. serde_json escapes it, so it cannot forge a line.
    let line = serde_json::json!({ "unix": when, "event": event, "id": cut(peer_id), "name": cut(peer_name), "session": conn });
    let mut f = std::fs::OpenOptions::new().create(true).append(true).open(path)?;
    writeln!(f, "{}", line)
}

fn cut(s: &str) -> String {
    s.chars().take(80).collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use hbb_common::password_security as pw;

    #[test]
    fn nothing_turns_the_rules_off() {
        apply_lock();
        for (k, v) in locked() {
            Config::set_option(k.to_owned(), "changed".to_owned());
            assert_eq!(Config::get_option(k), v, "{}", k);
        }
        let mut all = Config::get_options();
        all.insert("approve-mode".into(), "password".into());
        all.insert("verification-method".into(), "use-both-passwords".into());
        Config::set_options(all);
        assert_eq!(pw::approve_mode(), pw::ApproveMode::Click);
        assert!(!pw::permanent_enabled() && pw::temporary_enabled() && !pw::hide_cm());
        assert!(!Config::set_permanent_password("senha-fixa"));
        assert!(!Config::has_permanent_password());
        assert!(config::is_disable_installation());
        assert_eq!(*config::APP_NAME.read().unwrap(), "Avero Ajuda");
    }

    #[test]
    fn code_is_eight_digits_and_changes() {
        apply_lock();
        pw::update_temporary_password();
        let a = pw::temporary_password();
        assert!(a.len() == 8 && a.chars().all(|c| c.is_ascii_digit()), "{}", a.len());
        pw::update_temporary_password();
        assert_ne!(a, pw::temporary_password());
    }

    #[test]
    fn never_uses_the_public_rustdesk_server() {
        apply_lock();
        let s = Config::get_option("custom-rendezvous-server");
        assert!(!s.is_empty() && !s.contains("rustdesk"));
    }

    #[test]
    fn install_service_and_fixed_password_commands_are_refused() {
        for a in ["--install", "--install-service", "--service", "--tray", "--password", "--option", "--config", "--portable-service"] {
            assert!(blocked_arg(a), "{}", a);
        }
        assert!(blocked_arg("--password=1"));
        for a in ["--server", "--cm", "--version", "--installer"] {
            assert!(!blocked_arg(a), "{}", a);
        }
    }

    #[test]
    fn record_cannot_be_forged_by_the_name() {
        let p = std::env::temp_dir().join(format!("avero-ajuda-{}.jsonl", std::process::id()));
        std::fs::remove_file(&p).ok();
        record_to(&p, "asked", "123", "Aline\n{\"event\":\"ended\"}", 7).unwrap();
        record_to(&p, "started", "123", &"x".repeat(500), 7).unwrap();
        let t = std::fs::read_to_string(&p).unwrap();
        std::fs::remove_file(&p).ok();
        let l: Vec<serde_json::Value> = t.lines().map(|l| serde_json::from_str(l).unwrap()).collect();
        assert_eq!(l.len(), 2);
        assert_eq!(l[0]["event"], "asked");
        assert_eq!(l[1]["name"].as_str().unwrap().len(), 80);
    }
}
