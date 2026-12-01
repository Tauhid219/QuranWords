<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Word;
use App\Models\WordGroup;
use App\Support\Arabic;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminContentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->actingAs(User::factory()->create());
    }

    private function wordPayload(array $overrides = []): array
    {
        return array_merge([
            'arabic' => 'اسْم',
            'root' => 'س م و',
            'part_of_speech' => 'noun',
            'transliteration_bn' => 'ইসম',
            'transliteration_en' => 'ism',
            'meaning_bn' => 'নাম',
            'meaning_en' => 'name',
            'quran_frequency' => 39,
            'is_published' => '1',
        ], $overrides);
    }

    public function test_all_admin_pages_render(): void
    {
        $group = WordGroup::factory()->create();
        $word = Word::factory()->create(['word_group_id' => $group->id]);
        $word->examples()->create(['surah_number' => 1, 'ayah_number' => 1, 'word_form' => 'بِسْمِ', 'ayah_arabic' => 'بِسْمِ ٱللَّهِ']);

        foreach ([
            route('admin.dashboard'),
            route('admin.words.index'),
            route('admin.words.index', ['q' => 'ٱسم', 'group' => 'none']),
            route('admin.words.create'),
            route('admin.words.edit', $word),
            route('admin.groups.index'),
            route('admin.groups.create'),
            route('admin.groups.show', $group),
            route('admin.groups.edit', $group),
        ] as $url) {
            $this->get($url)->assertOk();
        }
    }

    public function test_arabic_plain_strips_harakat_and_normalises_alef(): void
    {
        $this->assertSame('اسم', Arabic::plain('ٱسْمِ'));
        $this->assertSame('الله', Arabic::plain('ٱللَّهِ'));
    }

    public function test_word_is_created_with_example(): void
    {
        $group = WordGroup::factory()->create();

        $this->post(route('admin.words.store'), $this->wordPayload([
            'word_group_id' => $group->id,
            'example' => [
                'surah_number' => 1, 'ayah_number' => 1, 'word_form' => 'بِسْمِ',
                'ayah_arabic' => 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                'translation_bn' => 'পরম করুণাময় অতি দয়ালু আল্লাহর নামে।',
            ],
        ]))->assertRedirect(route('admin.words.index'));

        $word = Word::with('example')->sole();
        $this->assertSame('اسم', $word->arabic_plain);
        $this->assertSame($group->id, $word->word_group_id);
        $this->assertSame(1, $word->position);
        $this->assertTrue($word->is_published);
        $this->assertSame('بِسْمِ', $word->example->word_form);
    }

    public function test_word_without_example_is_allowed_but_partial_example_is_rejected(): void
    {
        $this->post(route('admin.words.store'), $this->wordPayload())->assertSessionHasNoErrors();
        $this->assertSame(0, Word::sole()->examples()->count());

        $this->post(route('admin.words.store'), $this->wordPayload(['example' => ['surah_number' => 2]]))
            ->assertSessionHasErrors(['example.ayah_number', 'example.word_form', 'example.ayah_arabic']);
    }

    public function test_clearing_example_on_update_deletes_it(): void
    {
        $word = Word::factory()->create();
        $word->examples()->create(['surah_number' => 1, 'ayah_number' => 1, 'word_form' => 'x', 'ayah_arabic' => 'y']);

        $this->put(route('admin.words.update', $word), $this->wordPayload(['example' => ['surah_number' => '']]))
            ->assertSessionHasNoErrors();

        $this->assertSame(0, $word->examples()->count());
    }

    public function test_new_words_append_to_end_of_group_and_moving_appends_to_new_group(): void
    {
        [$a, $b] = WordGroup::factory()->count(2)->create();
        $w1 = Word::factory()->create(['word_group_id' => $a->id]);
        $w2 = Word::factory()->create(['word_group_id' => $a->id]);
        $w3 = Word::factory()->create(['word_group_id' => $b->id]);

        $this->assertSame([1, 2], [$w1->position, $w2->position]);

        $w1->update(['word_group_id' => $b->id]);
        $this->assertSame(2, $w1->fresh()->position);
        $this->assertSame(1, $w3->fresh()->position);
    }

    public function test_words_in_group_can_be_reordered(): void
    {
        $group = WordGroup::factory()->create();
        $other = WordGroup::factory()->create();
        $w1 = Word::factory()->create(['word_group_id' => $group->id]);
        $w2 = Word::factory()->create(['word_group_id' => $group->id]);
        $foreign = Word::factory()->create(['word_group_id' => $other->id]);

        $this->postJson(route('admin.groups.words.reorder', $group), ['ids' => [$w2->id, $w1->id, $foreign->id]])->assertOk();

        $this->assertSame(1, $w2->fresh()->position);
        $this->assertSame(2, $w1->fresh()->position);
        $this->assertSame(1, $foreign->fresh()->position, 'a word from another group must not be touched');
    }

    public function test_groups_can_be_reordered(): void
    {
        [$a, $b] = WordGroup::factory()->count(2)->create();

        $this->postJson(route('admin.groups.reorder'), ['ids' => [$b->id, $a->id]])->assertOk();

        $this->assertSame(1, $b->fresh()->sort_order);
        $this->assertSame(2, $a->fresh()->sort_order);
    }

    public function test_deleting_group_keeps_its_words(): void
    {
        $group = WordGroup::factory()->create();
        $word = Word::factory()->create(['word_group_id' => $group->id]);

        $this->delete(route('admin.groups.destroy', $group))->assertRedirect(route('admin.groups.index'));

        $this->assertNull($word->fresh()->word_group_id);
    }
}
