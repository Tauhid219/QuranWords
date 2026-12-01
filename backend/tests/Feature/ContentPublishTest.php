<?php

namespace Tests\Feature;

use App\Models\ContentVersion;
use App\Models\User;
use App\Models\Word;
use App\Models\WordGroup;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ContentPublishTest extends TestCase
{
    use RefreshDatabase;

    public function test_version_endpoint_reports_zero_before_anything_is_published(): void
    {
        $this->getJson('/api/v1/content/version')->assertOk()->assertJson(['version' => 0]);
        $this->getJson('/api/v1/content')->assertNotFound();
    }

    public function test_publish_creates_snapshot_with_only_published_words(): void
    {
        $user = User::factory()->create();
        $group = WordGroup::factory()->create(['title_bn' => 'ধাপ ১']);
        $emptyGroup = WordGroup::factory()->create();
        $word = Word::factory()->create(['word_group_id' => $group->id, 'is_published' => true]);
        $word->examples()->create(['surah_number' => 1, 'ayah_number' => 1, 'word_form' => 'بِسْمِ', 'ayah_arabic' => 'بِسْمِ ٱللَّهِ']);
        Word::factory()->create(['word_group_id' => $emptyGroup->id, 'is_published' => false, 'meaning_en' => 'draft']);

        $this->actingAs($user)->get(route('admin.publish.index'))->assertOk()->assertSee('changes the app does not have');

        $this->actingAs($user)->post(route('admin.publish.store'), ['notes' => 'first'])->assertSessionHas('success');

        $this->getJson('/api/v1/content/version')->assertJson(['version' => 1, 'word_count' => 1, 'group_count' => 1]);

        $this->getJson('/api/v1/content')
            ->assertOk()
            ->assertJsonPath('schema', 1)
            ->assertJsonPath('version', 1)
            ->assertJsonCount(1, 'groups')
            ->assertJsonPath('groups.0.title_bn', 'ধাপ ১')
            ->assertJsonCount(1, 'words')
            ->assertJsonPath('words.0.arabic', 'اسْم')
            ->assertJsonPath('words.0.part_of_speech', 'noun')
            ->assertJsonPath('words.0.example.surah', 1)
            ->assertJsonPath('words.0.example.word_form', 'بِسْمِ')
            ->assertJsonMissing(['meaning_en' => 'draft'])
            ->assertJsonMissing(['notes' => null]);
    }

    public function test_publishing_twice_without_changes_is_refused_and_a_change_creates_v2(): void
    {
        $user = User::factory()->create();
        $word = Word::factory()->create(['is_published' => true]);

        $this->actingAs($user)->post(route('admin.publish.store'))->assertSessionHas('success');
        $this->actingAs($user)->post(route('admin.publish.store'))->assertSessionHas('error');
        $this->assertSame(1, ContentVersion::count());

        $word->update(['meaning_bn' => 'নাম (সংশোধিত)']);

        $this->actingAs($user)->post(route('admin.publish.store'))->assertSessionHas('success');
        $this->getJson('/api/v1/content')->assertJsonPath('version', 2)->assertJsonPath('words.0.meaning_bn', 'নাম (সংশোধিত)');
    }

    public function test_publish_is_refused_when_no_word_is_published(): void
    {
        Word::factory()->create(['is_published' => false]);

        $this->actingAs(User::factory()->create())->post(route('admin.publish.store'))->assertSessionHas('error');
        $this->assertSame(0, ContentVersion::count());
    }

    public function test_export_command_writes_latest_payload(): void
    {
        Word::factory()->create(['is_published' => true]);
        $this->actingAs(User::factory()->create())->post(route('admin.publish.store'));

        $path = sys_get_temp_dir().'/qw-content-test.json';
        @unlink($path);

        $this->artisan('content:export', ['path' => $path])->assertSuccessful();

        $this->assertSame(1, json_decode(file_get_contents($path), true)['version']);
        unlink($path);
    }

    public function test_publish_page_requires_login(): void
    {
        $this->get(route('admin.publish.index'))->assertRedirect(route('admin.login'));
        $this->post(route('admin.publish.store'))->assertRedirect(route('admin.login'));
    }
}
