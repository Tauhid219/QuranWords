<?php

namespace App\Enums;

enum PartOfSpeech: string
{
    case Noun = 'noun';
    case Verb = 'verb';
    case Particle = 'particle';

    public function labelBn(): string
    {
        return match ($this) {
            self::Noun => 'ইসম',
            self::Verb => 'ফে\'ল',
            self::Particle => 'হরফ',
        };
    }

    public function labelEn(): string
    {
        return match ($this) {
            self::Noun => 'Noun',
            self::Verb => 'Verb',
            self::Particle => 'Particle',
        };
    }
}
