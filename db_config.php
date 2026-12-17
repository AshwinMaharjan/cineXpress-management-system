<?php
/**
 * CineXpress - shared database connection and site settings.
 *
 * Online (Render): reads the DB_* environment variables and connects to
 * TiDB Cloud over a secure (TLS) connection.
 * On your PC (XAMPP): no DB_* variables are set, so it falls back to
 * localhost / root / no password / dbmovies, exactly like before.
 */

if (!function_exists('cx_db_connect')) {
    function cx_db_connect()
    {
        $host = getenv('DB_HOST') ?: 'localhost';
        $user = getenv('DB_USER') ?: 'root';
        $pass = getenv('DB_PASS') !== false ? getenv('DB_PASS') : '';
        $name = getenv('DB_NAME') ?: 'dbmovies';
        $port = (int) (getenv('DB_PORT') ?: 3306);

        $con = mysqli_init();
        $flags = 0;

        // Remote database (TiDB Cloud) requires TLS.
        if ($host !== 'localhost' && $host !== '127.0.0.1') {
            $ca = getenv('DB_SSL_CA') ?: '/etc/ssl/certs/ca-certificates.crt';
            mysqli_ssl_set($con, null, null, $ca, null, null);
            $flags = MYSQLI_CLIENT_SSL;
        }

        mysqli_report(MYSQLI_REPORT_OFF);
        if (!@mysqli_real_connect($con, $host, $user, $pass, $name, $port, null, $flags)) {
            die("Connection failed: " . mysqli_connect_error());
        }

        mysqli_set_charset($con, 'utf8mb4');

        // Behave like XAMPP's relaxed defaults (the code relies on them).
        mysqli_query($con, "SET SESSION sql_mode = 'NO_ENGINE_SUBSTITUTION'");

        return $con;
    }
}

/**
 * Public base address of the site (for eSewa return links).
 * Online: https://<your-app>.onrender.com
 * Locally: http://localhost/updated_cinema_hall
 * Override with the APP_URL environment variable if needed.
 */
if (!function_exists('cx_base_url')) {
    function cx_base_url()
    {
        $env = getenv('APP_URL');
        if ($env) {
            return rtrim($env, '/');
        }
        $proto = $_SERVER['HTTP_X_FORWARDED_PROTO']
            ?? ((!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http');
        $host = $_SERVER['HTTP_HOST'] ?? 'localhost';
        // Folder of the project inside the web root:
        // "" online, "/updated_cinema_hall" on XAMPP
        $docroot = rtrim(realpath($_SERVER['DOCUMENT_ROOT'] ?? '') ?: '', '/\\');
        $path = rtrim(str_replace('\\', '/', substr(__DIR__, strlen($docroot))), '/');
        return $proto . '://' . $host . $path;
    }
}

$con = cx_db_connect();
