<?php

namespace App\Tests\Behat\Context;

use Behat\Behat\Context\Context;
use Behat\Step\Then;
use Behat\Step\When;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\KernelInterface;

/**
 * Basic steps to test pages through the Symfony kernel, without a browser.
 */
final class HomeContext implements Context
{
    private ?Response $response = null;

    public function __construct(
        private readonly KernelInterface $kernel,
    ) {
    }

    #[When('I visit the page :path')]
    public function iVisitThePage(string $path): void
    {
        $this->response = $this->kernel->handle(Request::create($path, 'GET'));
    }

    #[Then('the response status code should be :code')]
    public function theResponseStatusCodeShouldBe(int $code): void
    {
        $actual = $this->getResponse()->getStatusCode();

        if ($actual !== $code) {
            throw new \RuntimeException(\sprintf('Expected HTTP status code %d, got %d.', $code, $actual));
        }
    }

    #[Then('the page should contain :text')]
    public function thePageShouldContain(string $text): void
    {
        if (!str_contains((string) $this->getResponse()->getContent(), $text)) {
            throw new \RuntimeException(\sprintf('The text "%s" was not found on the page.', $text));
        }
    }

    private function getResponse(): Response
    {
        return $this->response ?? throw new \LogicException('No page has been visited yet.');
    }
}
