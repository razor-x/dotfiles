import { existsSync } from 'node:fs'
import { basename } from 'node:path'
import { stripVTControlCharacters } from 'node:util'
import type { ExtensionAPI } from '@earendil-works/pi-coding-agent'
import { Container, SelectList, Text } from '@earendil-works/pi-tui'
import {
  listTakeoverOwners,
  requestTakeover,
  startTakeoverService,
  type TakeoverService,
} from './lib/takeover.ts'

function preview(text: string): string {
  return stripVTControlCharacters(text)
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 600)
}

const stateKey = Symbol.for('dotfiles.pi.takeover')
const processState = globalThis as typeof globalThis & {
  [stateKey]?: Promise<TakeoverService>
}

export default function takeover(pi: ExtensionAPI): void {
  pi.on('session_start', async (_event, ctx) => {
    if (ctx.mode !== 'tui') {
      return
    }
    try {
      processState[stateKey] ??= startTakeoverService()
      const service = await processState[stateKey]
      service.bind(
        () => {
          const sessionFile = ctx.sessionManager.getSessionFile()
          if (!sessionFile || !existsSync(sessionFile)) {
            return undefined
          }
          const prompts = ctx.sessionManager.getBranch().flatMap((entry) => {
            if (entry.type !== 'message' || entry.message.role !== 'user') {
              return []
            }
            const content = entry.message.content
            const text =
              typeof content === 'string'
                ? content
                : content
                    .filter((block) => block.type === 'text')
                    .map((block) => block.text)
                    .join(' ')
            return [preview(text) || '[Image-only request]']
          })
          return {
            sessionFile,
            name:
              ctx.sessionManager.getSessionName() ||
              prompts[0] ||
              basename(sessionFile, '.jsonl'),
            cwd: ctx.cwd,
            firstPrompt: prompts[0],
            latestPrompt: prompts.at(-1),
          }
        },
        () => {
          ctx.ui.notify(
            'Session takeover requested; exiting after queued work and cleanup finish.',
            'info',
          )
          ctx.shutdown()
        },
      )
    } catch (error) {
      delete processState[stateKey]
      ctx.ui.notify(`Session takeover unavailable: ${String(error)}`, 'warning')
    }
  })

  pi.on('session_shutdown', async () => {
    // Process-scoped IPC must survive reloads and remain open until actual exit,
    // not merely until our shutdown handler (other extensions may still write).
    const service = await processState[stateKey]?.catch(() => undefined)
    service?.unbind()
  })

  pi.registerCommand('takeover', {
    description:
      'Take over an active session from another interactive Pi process',
    handler: async (_args, ctx) => {
      if (ctx.mode !== 'tui') {
        ctx.ui.notify('/takeover requires interactive mode.', 'warning')
        return
      }

      let sessionFile: string
      try {
        await ctx.waitForIdle()
        const owners = (await listTakeoverOwners()).filter(
          (owner) => owner.pid !== process.pid,
        )
        if (owners.length === 0) {
          ctx.ui.notify(
            'No active sessions found. The owner must have the takeover extension loaded.',
            'info',
          )
          return
        }

        const selected = await ctx.ui.custom<
          (typeof owners)[number] | undefined
        >(
          (tui, theme, keybindings, done) => {
            const container = new Container()
            container.addChild(new Text('Take over an active session', 0, 1))
            const list = new SelectList(
              owners.map((owner) => ({
                value: owner.socketPath,
                label: preview(owner.name),
                description: preview(owner.cwd || 'Directory unavailable'),
              })),
              Math.min(owners.length, 6),
              {
                selectedPrefix: (text) => theme.fg('accent', text),
                selectedText: (text) => theme.fg('accent', text),
                description: (text) => theme.fg('muted', text),
                scrollInfo: (text) => theme.fg('dim', text),
                noMatch: (text) => theme.fg('warning', text),
              },
            )
            container.addChild(list)
            const details = new Text('', 0, 1)
            container.addChild(details)
            const showDetails = (value: string) => {
              const owner = owners.find((owner) => owner.socketPath === value)
              if (!owner) {
                return
              }
              details.setText(
                [
                  theme.fg(
                    'muted',
                    `${preview(owner.cwd || 'Directory unavailable')} · PID ${owner.pid}`,
                  ),
                  `Started: ${preview(owner.firstPrompt || 'Preview unavailable; reload Pi in the owner window.')}`,
                  `Latest: ${preview(owner.latestPrompt || owner.firstPrompt || 'Unavailable')}`,
                ].join('\n'),
              )
            }
            showDetails(owners[0].socketPath)
            list.onSelectionChange = (item) => showDetails(item.value)
            list.onSelect = (item) =>
              done(owners.find((owner) => owner.socketPath === item.value))
            list.onCancel = () => done(undefined)
            container.addChild(
              new Text(
                theme.fg('dim', '↑↓ navigate · enter select · esc cancel'),
                0,
                0,
              ),
            )
            return {
              capturesViewportInput: list.capturesViewportInput,
              render: (width) => container.render(width),
              invalidate: () => container.invalidate(),
              handleInput(data) {
                if (keybindings.matches(data, 'tui.select.cancel')) {
                  done(undefined)
                } else if (keybindings.matches(data, 'tui.select.confirm')) {
                  const item = list.getSelectedItem()
                  if (item) {
                    list.onSelect?.(item)
                  }
                } else {
                  list.handleInput(data)
                }
                tui.requestRender()
              },
            }
          },
          {
            blocked: {
              kind: 'question',
              message: 'Take over an active session',
            },
          },
        )
        if (!selected) {
          return
        }
        const confirmed = await ctx.ui.select(
          `Take over ${preview(selected.name)} from PID ${selected.pid}? It will finish queued work and exit.`,
          ['Yes, take over', 'No'],
        )
        if (confirmed !== 'Yes, take over') {
          return
        }

        const currentOwners = await listTakeoverOwners()
        if (
          currentOwners.filter(
            (owner) => owner.sessionFile === selected.sessionFile,
          ).length !== 1
        ) {
          throw new Error(
            'Session has no owner or multiple owners. Refusing takeover; check the other Pi windows.',
          )
        }
        ctx.ui.notify(
          'Waiting up to 5 minutes for the owner to finish and exit. It will not be force-killed.',
          'info',
        )
        await requestTakeover(selected)
        sessionFile = selected.sessionFile
      } catch (error) {
        ctx.ui.notify(`Takeover failed: ${String(error)}`, 'error')
        return
      }
      // shortcut: this command coordinates only cooperating interactive owners;
      // universal pre-open locking needs Pi core support.
      await ctx.switchSession(sessionFile)
    },
  })
}
