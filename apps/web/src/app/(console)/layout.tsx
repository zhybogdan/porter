'use client';

import { useQueryClient } from '@tanstack/react-query';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import type { ReactNode } from 'react';
import { Button } from '@/components/ui/button';
import { useMe } from '@/lib/me';
import { setAccessToken } from '@/lib/session';
import { cn } from '@/lib/utils';

const SECTIONS = [
  { href: '/requests', label: 'Requests' },
  { href: '/properties', label: 'Buildings' },
] as const;

/**
 * The frame of every signed-in page, as the A · Dispatch board draws it: a
 * top bar with who is signed in, the sections on the left, the page in the
 * rest. On a phone the sections move into a row under the top bar.
 */
export default function ConsoleLayout({ children }: { children: ReactNode }) {
  const router = useRouter();
  const pathname = usePathname();
  const queryClient = useQueryClient();
  const me = useMe();

  async function signOut(): Promise<void> {
    await fetch('/session/logout', { method: 'POST' }).catch(() => undefined);
    setAccessToken(null);
    queryClient.clear();
    router.replace('/login');
  }

  return (
    <div className="flex min-h-dvh flex-col">
      <header className="flex h-14 shrink-0 items-center gap-6 border-b px-4 sm:px-5">
        <Link href="/" className="flex items-center gap-2.5 text-base font-bold">
          <span
            aria-hidden="true"
            className="grid size-6.5 place-items-center rounded-md bg-primary text-sm text-primary-foreground"
          >
            P
          </span>
          Porter
        </Link>
        <div className="ml-auto flex items-center gap-3">
          {me.data && (
            <p className="text-right text-sm leading-tight">
              <span className="block">{me.data.fullName}</span>
              <span className="text-xs text-muted-foreground capitalize">{me.data.role}</span>
            </p>
          )}
          <Button variant="outline" onClick={() => void signOut()}>
            Sign out
          </Button>
        </div>
      </header>

      <div className="flex flex-1 flex-col md:flex-row">
        <nav
          aria-label="Main"
          className="flex shrink-0 gap-1 overflow-x-auto border-b px-3 py-2 md:w-52 md:flex-col md:border-r md:border-b-0 md:py-4"
        >
          {SECTIONS.map(({ href, label }) => {
            const current = pathname === href || pathname.startsWith(`${href}/`);
            return (
              <Link
                key={href}
                href={href}
                aria-current={current ? 'page' : undefined}
                className={cn(
                  'rounded-md px-2.5 py-2 text-sm whitespace-nowrap text-muted-foreground hover:text-foreground',
                  current && 'bg-accent font-semibold text-foreground',
                )}
              >
                {label}
              </Link>
            );
          })}
        </nav>
        <main className="flex min-w-0 flex-1 flex-col gap-6 p-4 sm:p-6">{children}</main>
      </div>
    </div>
  );
}
