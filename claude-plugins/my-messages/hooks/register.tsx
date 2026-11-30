import type { Register } from 'claude-code'

export const register: Register = on => {
  on('ui.render', { component: 'UserMessage' }, ($, e, next) => {
    // only prompts you typed; notifications and agent messages keep the default look
    if (e.props.origin.kind !== 'composer') return next(e)
    const { Box, Text } = $.ui.resolve(e)
    return (
      <Box borderStyle="round" borderColor="#f5a623"
        paddingX={1} marginTop={1}>
        <Text bold>{e.props.text}</Text>
      </Box>
    )
  })

  // "Answered Claude's questions" is drawn by AskUserQuestion's result row
  on('ui.render', { component: 'ToolResult' }, async ($, e, next) => {
    if (e.props.tool !== 'AskUserQuestion') return next(e)
    const { Box } = $.ui.resolve(e)
    return (
      <Box borderStyle="round" borderColor="#c8a2c8" paddingX={1}>
        {/* the engine's row opens with a blank line; pull it up under the border */}
        <Box marginTop={-1}>{await next(e)}</Box>
      </Box>
    )
  })
}
