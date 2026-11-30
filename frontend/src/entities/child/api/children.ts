import { useQuery } from '@tanstack/react-query'
import { api, unwrap, type Child } from '@/shared/api'

export const childKeys = {
  all: ['children'] as const,
  one: (id: string) => ['children', id] as const,
}

function isFullProfile(profile: Child | { id: string }): profile is Child {
  return 'first_name' in profile
}

export function useChildMetadataList() {
  return useQuery({
    queryKey: ['admin-child-metadata'],
    queryFn: async () => unwrap(await api.GET('/children')),
  })
}

export function useChildren() {
  return useQuery({ queryKey: childKeys.all, queryFn: async (): Promise<Child[]> => unwrap(await api.GET('/children')).filter(isFullProfile) })
}

export function useChild(id: string, enabled = true) {
  return useQuery({
    queryKey: childKeys.one(id),
    enabled,
    queryFn: async (): Promise<Child> => {
      const profile = unwrap(await api.GET('/children/{childId}', { params: { path: { childId: id } } }))
      if (!isFullProfile(profile)) throw new Error('Full child profile is unavailable')
      return profile
    },
  })
}
