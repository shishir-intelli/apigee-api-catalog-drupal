#!/bin/bash -ex

# CI test-functional.sh hook implementation.

export SIMPLETEST_BASE_URL="http://127.0.0.1"
export SIMPLETEST_DB="sqlite://127.0.0.1//tmp/drupal.sqlite"
export BROWSERTEST_OUTPUT_DIRECTORY="/var/www/html/sites/simpletest"

if [ ! -f dependencies_updated ]
then
  ./update-dependencies.sh $1 $2
fi

# This is the command used by the base image to serve Drupal.
apache2-foreground&

robo override:phpunit-config $1

mkdir -p artifacts/coverage-xml
mkdir -p artifacts/coverage-html
mkdir -p sites/simpletest
chmod -R 777 artifacts
chmod -R 777 sites/simpletest

robo do:extra $2
export SYMFONY_DEPRECATIONS_HELPER=disabled

sudo -E -u www-data vendor/bin/phpunit --debug --verbose --log-junit /tmp/artifacts/phpunit/phpunit.xml -c core --group $1 --coverage-html artifacts/coverage-html --coverage-clover artifacts/coverage.xml --testsuite functional | circleci tests split --split-by=timings
