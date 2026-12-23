<?php

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

# A shell-style comment
#Another one, without a space
#
// Attributes are code, also when they are the only thing on a line
#[ORM\Entity]
#[ORM\Table(name: 'app_user')] # a comment after an attribute
class User
{
    #[ORM\Id, ORM\GeneratedValue]
    #[ORM\Column(type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(
        name: 'full_name',
        length: 255,
    )]
    private string $name = '';

    ## [not an attribute]
    # #[ORM\Column] a commented out attribute
    public function login(
        #[\SensitiveParameter] string $password,
    ): bool {
        return $password !== '#'; # a comment after code
    }
}
