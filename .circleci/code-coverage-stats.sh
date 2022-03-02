#!/bin/bash -ex

export SIMPLETEST_BASE_URL="http://127.0.0.1"
export SIMPLETEST_DB="sqlite://127.0.0.1//tmp/drupal.sqlite"
export BROWSERTEST_OUTPUT_DIRECTORY="/var/www/html/sites/simpletest"

if [ ! -f dependencies_updated ]
then
  ./update-dependencies.sh $1 $2
fi

robo override:phpunit-config $1

mkdir -p artifacts/coverage-xml
mkdir -p artifacts/coverage-html
mkdir -p sites/simpletest
chmod -R 777 artifacts
chmod -R 777 sites/simpletest

export SYMFONY_DEPRECATIONS_HELPER=disabled

sudo -E -u www-data robo test:coverage $1 artifacts || true
tar czf artifacts/coverage.tar.gz -C artifacts coverage-html coverage-xml
