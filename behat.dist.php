<?php

use App\Tests\Behat\Context\HomeContext;
use Behat\Config\Config;
use Behat\Config\Extension;
use Behat\Config\Profile;
use Behat\Config\Suite;
use FriendsOfBehat\SymfonyExtension\ServiceContainer\SymfonyExtension;

return (new Config())
    ->withProfile(
        (new Profile('default'))
            ->withExtension(new Extension(SymfonyExtension::class, [
                'bootstrap' => 'tests/bootstrap.php',
                'kernel' => [
                    'class' => App\Kernel::class,
                    'environment' => 'test',
                ],
            ]))
            ->withSuite(
                (new Suite('default'))
                    ->withPaths('%paths.base%/tests/Behat/features')
                    ->withContexts(HomeContext::class)
            )
    );
