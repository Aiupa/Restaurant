<?php

// Project coding style rules: Symfony standard.
// Run make phpcs to check, make phpcsfix to fix.
$finder = new PhpCsFixer\Finder()
    ->in(__DIR__)
    ->exclude(['var', 'vendor', 'config/secrets'])
    ->notPath(['config/bundles.php', 'config/reference.php'])
;

return new PhpCsFixer\Config()
    ->setRules([
        '@Symfony' => true,
    ])
    // PHP CS Fixer 3.95 only knows syntax up to PHP 8.5: allow it to run
    // on PHP 8.6 until a release officially supports it.
    ->setUnsupportedPhpVersionAllowed(true)
    ->setParallelConfig(PhpCsFixer\Runner\Parallel\ParallelConfigFactory::detect())
    ->setCacheFile(__DIR__.'/var/.php-cs-fixer.cache')
    ->setFinder($finder)
    ;