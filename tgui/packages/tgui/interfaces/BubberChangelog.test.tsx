import { expect, it, spyOn } from 'bun:test';
import { fireEvent, render, screen } from '@testing-library/react';
import { gameDataAtom, store } from '../events/store';
import { BubberChangelog } from './BubberChangelog';

it('opens TianGuan first and browses each bundled upstream archive by its own month', async () => {
  const previousData = store.get(gameDataAtom);
  store.set(gameDataAtom, {
    dates: ['2026-11', '2026-10', '2026-09'],
    upstream_dates: {
      tg: ['2026-09'],
      bubber: ['2026-10'],
      splurt: ['2026-11', '2026-10'],
    },
    translated_dates: ['2026-11'],
    localization_dates: ['2026-11'],
    tianguan_dates: ['2026-11', '2026-09'],
  });
  const files = {
    '2026-09.yml': '2026-09-23:\n  TG:\n  - bugfix: Upstream entry',
    'bubber_2026-10.yml': '2026-10-01:\n  Bubber:\n  - qol: Bubber entry',
    'splurt_2026-10.yml': '2026-10-01:\n  SPLURT:\n  - qol: Older SPLURT entry',
    'splurt_2026-11.yml': '2026-11-26:\n  SPLURT:\n  - qol: SPLURT entry',
    'changelog-translation-2026-11.json': '{"SPLURT entry":"已翻译的更新"}',
    'localization-2026-11.yml':
      '2026-11-18:\n  Team:\n  - bugfix: 汉化修复记录\n' +
      '  - spellcheck: 更新社区校对译文。完整改动见 https://github.com/sernseek/S.P.L.U.R.T-tg/pull/1',
    'tianguan-2026-11.yml':
      '2026-11-27:\n  TianGuan:\n  - admin: 管理员可在传真面板选用团结联盟印章。',
    'tianguan-2026-09.yml':
      '2026-09-05:\n  TianGuan:\n  - bugfix: 较早的天关更新',
  };
  const request = spyOn(
    globalThis as { fetch: (input: RequestInfo | URL) => Promise<Response> },
    'fetch',
  ).mockImplementation(async (input) => {
    const text = files[String(input)];
    return new Response(text, { status: text ? 200 : 404 });
  });
  try {
    render(<BubberChangelog />);
    expect(
      await screen.findByText('管理员可在传真面板选用团结联盟印章。'),
    ).toBeDefined();
    expect(request.mock.calls.map(([input]) => String(input))).toEqual([
      'tianguan-2026-11.yml',
    ]);

    fireEvent.click(screen.getByText('Upstream changelogs'));
    expect(await screen.findByText('Upstream entry')).toBeDefined();
    expect(screen.queryByText('Bubber entry')).toBeNull();
    const relationship =
      '/tg/station → Bubberstation → SPLURT → SPLURT-zh → TianGuan';
    expect(screen.queryByText(relationship)).toBeNull();
    fireEvent.click(screen.getByText('Upstream relationship'));
    expect(screen.getByText(relationship)).toBeDefined();
    fireEvent.click(screen.getByText('Upstream relationship'));
    expect(screen.queryByText(relationship)).toBeNull();

    fireEvent.click(screen.getByText('Bubber'));
    expect(await screen.findByText('Bubber entry')).toBeDefined();
    expect(screen.queryByText('Upstream entry')).toBeNull();
    expect(request.mock.calls.map(([input]) => String(input))).not.toContain(
      'splurt_2026-10.yml',
    );
    fireEvent.click(screen.getByText('SPLURT'));
    expect(await screen.findByText('已翻译的更新')).toBeDefined();
    expect(screen.queryByText('Bubber entry')).toBeNull();
    expect(screen.queryByText('Older SPLURT entry')).toBeNull();
    fireEvent.click(screen.getByText('2026-11'));
    fireEvent.click(await screen.findByText('2026-10'));
    expect(await screen.findByText('Older SPLURT entry')).toBeDefined();

    fireEvent.click(screen.getByText('Localization changes'));
    expect(await screen.findByText('汉化修复记录')).toBeDefined();
    expect(
      screen.queryByText('管理员可在传真面板选用团结联盟印章。'),
    ).toBeNull();
    expect(
      screen.getByRole('link', { name: 'PR #1' }).getAttribute('href'),
    ).toBe('https://github.com/sernseek/S.P.L.U.R.T-tg/pull/1');
    expect(screen.queryByText('已翻译的更新')).toBeNull();
    expect(
      screen
        .getByRole('link', { name: 'NovaSector localization history' })
        .getAttribute('href'),
    ).toBe(
      'https://github.com/sernseek/NovaSector/tree/master/html/changelogs/localization/archive',
    );

    fireEvent.click(screen.getByText('TianGuan updates'));
    expect(
      await screen.findByText('管理员可在传真面板选用团结联盟印章。'),
    ).toBeDefined();
    expect(screen.queryByText('汉化修复记录')).toBeNull();
    expect(screen.queryByText('已翻译的更新')).toBeNull();
    fireEvent.click(screen.getAllByText('November 2026')[0]);
    fireEvent.click(await screen.findByText('September 2026'));
    expect(await screen.findByText('较早的天关更新')).toBeDefined();

    fireEvent.click(screen.getByText('Localization changes'));
    expect(await screen.findByText('汉化修复记录')).toBeDefined();
    expect(screen.queryByText('较早的天关更新')).toBeNull();
  } finally {
    request.mockRestore();
    store.set(gameDataAtom, previousData);
  }
});

it('keeps the combined changelog for builds without TianGuan archives', async () => {
  const previousData = store.get(gameDataAtom);
  store.set(gameDataAtom, { dates: ['2026-10'] });
  const files = {
    '2026-10.yml': '2026-10-01:\n  TG:\n  - bugfix: Upstream entry',
    'bubber_2026-10.yml': '2026-10-01:\n  Bubber:\n  - qol: Bubber entry',
    'splurt_2026-10.yml': '2026-10-01:\n  SPLURT:\n  - qol: SPLURT entry',
  };
  const request = spyOn(
    globalThis as { fetch: (input: RequestInfo | URL) => Promise<Response> },
    'fetch',
  ).mockImplementation(async (input) => new Response(files[String(input)]));
  try {
    render(<BubberChangelog />);
    expect(await screen.findByText('Upstream entry')).toBeDefined();
    expect(screen.getByText('Bubber entry')).toBeDefined();
    expect(screen.getByText('SPLURT entry')).toBeDefined();
    expect(screen.queryByText('Upstream relationship')).toBeNull();
    expect(screen.queryByText('TianGuan updates')).toBeNull();
  } finally {
    request.mockRestore();
    store.set(gameDataAtom, previousData);
  }
});
