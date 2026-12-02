import { View, Text } from '@tarojs/components'
import './index.scss'

export default function Index () {
  return (
    <View className='index'>
      <Text className='index__eyebrow'>ORBIT</Text>
      <Text className='index__title'>Your day, in orbit.</Text>
      <Text className='index__hint'>时间线日程与每日打卡即将在这里展开。</Text>
    </View>
  )
}
