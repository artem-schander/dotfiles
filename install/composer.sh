#!/bin/sh

# Work in a throwaway directory so nothing is left behind in the caller's cwd
previous_directory=$(pwd)
work_directory=$(mktemp -d) || exit 1
cd "$work_directory" || exit 1

finish() {
    cd "$previous_directory" || true
    rm -rf "$work_directory"
}

EXPECTED_SIGNATURE=$(wget -q -O - https://composer.github.io/installer.sig)
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
ACTUAL_SIGNATURE=$(php -r "echo hash_file('SHA384', 'composer-setup.php');")

if [ -z "$EXPECTED_SIGNATURE" ] || [ "$EXPECTED_SIGNATURE" != "$ACTUAL_SIGNATURE" ]
then
    >&2 echo 'ERROR: Invalid installer signature'
    finish
    return 1 2>/dev/null || exit 1
fi

php composer-setup.php --quiet
RESULT=$?
if [ "$RESULT" -ne 0 ] || [ ! -f composer.phar ]; then
    >&2 echo 'ERROR: Composer installation failed'
    finish
    return 1 2>/dev/null || exit 1
fi

if [ -w /usr/local/bin ]; then
    mv composer.phar /usr/local/bin/composer
else
    sudo mv composer.phar /usr/local/bin/composer
fi
RESULT=$?
finish
return "$RESULT" 2>/dev/null || exit "$RESULT"

# composer global require friendsofphp/php-cs-fixer squizlabs/php_codesniffer
